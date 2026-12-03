import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../models/roles.dart';
import '../models/visit.dart';
import 'society_repository.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.publishedAt,
    this.emergency = false,
    this.pinned = false,
    this.audienceBlocks,
    this.audienceRoles,
  });

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        publishedAt: DateTime.parse(j['published_at'] as String).toLocal(),
        emergency: j['is_emergency'] as bool? ?? false,
        pinned: j['pinned'] as bool? ?? false,
        audienceBlocks: (j['audience_blocks'] as List?)?.cast<String>(),
        audienceRoles: (j['audience_roles'] as List?)?.map((r) => MemberRole.parse(r as String)).toList(),
      );

  final String id;
  final String title;
  final String body;
  final DateTime publishedAt;
  final bool emergency;
  final bool pinned;

  /// Null: everyone.
  final List<String>? audienceBlocks;
  final List<MemberRole>? audienceRoles;

  /// Emergencies stay on screen for a day.
  bool get activeEmergency => emergency && DateTime.now().difference(publishedAt) < const Duration(hours: 24);
}

class NewNotice {
  const NewNotice({
    required this.title,
    required this.body,
    this.emergency = false,
    this.pinned = false,
    this.blocks,
    this.roles,
  });
  final String title;
  final String body;
  final bool emergency;
  final bool pinned;
  final List<String>? blocks;
  final List<MemberRole>? roles;
}

class NoticeStats {
  const NoticeStats({required this.audience, required this.read});
  final int audience;
  final int read;
}

class Block {
  const Block(this.id, this.name);
  final String id;
  final String name;
}

class TicketCategory {
  const TicketCategory({required this.id, required this.name, required this.slaHours});
  final String id;
  final String name;
  final int slaHours;
}

enum TicketStatus {
  open,
  assigned,
  inProgress,
  resolved,
  closed,
  reopened;

  static TicketStatus parse(String s) => s == 'in_progress' ? inProgress : TicketStatus.values.byName(s);
  bool get active => this != resolved && this != closed;
}

class Ticket {
  const Ticket({
    required this.id,
    required this.number,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.slaDueAt,
    this.unitId,
    this.unitLabel,
    this.location,
    this.assignedTo,
    this.raisedBy,
    this.rating,
    this.photoPaths = const [],
    this.escalationLevel = 0,
  });

  factory Ticket.fromJson(Map<String, dynamic> j, {String? unitLabel}) => Ticket(
        id: j['id'] as String,
        number: (j['ticket_no'] as num?)?.toInt() ?? 0,
        category: j['category'] as String,
        description: j['description'] as String,
        status: TicketStatus.parse(j['status'] as String),
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        slaDueAt: DateTime.parse(j['sla_due_at'] as String).toLocal(),
        unitId: j['unit_id'] as String?,
        unitLabel: unitLabel,
        location: j['location'] as String?,
        assignedTo: j['assigned_to'] as String?,
        raisedBy: j['raised_by'] as String?,
        rating: (j['rating'] as num?)?.toInt(),
        photoPaths: [for (final p in (j['photo_paths'] as List? ?? const [])) p as String],
        escalationLevel: (j['escalation_level'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final int number;
  final String category;
  final String description;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime slaDueAt;
  final String? unitId;
  final String? unitLabel;
  final String? location;
  final String? assignedTo;
  final String? raisedBy;
  final int? rating;
  final List<String> photoPaths;
  final int escalationLevel;

  bool get overdue => status.active && DateTime.now().isAfter(slaDueAt);
}

class TicketComment {
  const TicketComment({required this.body, required this.createdAt, this.event = false, this.authorName});
  final String body;
  final DateTime createdAt;

  /// A step logged by the helpdesk (assigned, resolved...), not a person's message.
  final bool event;

  /// 'me' for the signed-in person's own comments; otherwise null.
  final String? authorName;
  bool get mine => authorName == 'me';
}

class Assignee {
  const Assignee(this.userId, this.name);
  final String userId;
  final String name;
}

enum TicketAction {
  assign,
  start,
  resolve,
  close,
  reopen;
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

/// Notices and the helpdesk (FR-COM-01/04, FR-HELP-01..03). Who sees what,
/// and every helpdesk step, is enforced in the database
/// (20270510000000_notices_helpdesk.sql).
abstract interface class CommunityRepository {
  /// Notices the caller may see, pinned and newest first, live.
  Stream<List<Notice>> watchNotices(String societyId);
  Future<Set<String>> readNoticeIds();
  Future<void> markRead(String noticeId);
  Future<void> publish(String societyId, NewNotice notice);
  Future<Map<String, NoticeStats>> noticeStats(String societyId);
  Future<List<Block>> blocks(String societyId);

  Future<List<TicketCategory>> categories(String societyId);

  /// The caller's complaints (residents) or every complaint (committee), live.
  Stream<List<Ticket>> watchTickets(String societyId);
  Future<Ticket> raise(String societyId,
      {String? unitId, required String categoryId, required String description, String? location, List<List<int>> photos});
  Future<List<TicketComment>> comments(String ticketId);
  Future<void> comment(String ticketId, String body);
  Future<void> act(String ticketId, TicketAction action, {String? note, String? assignee, int? rating});
  Future<List<Assignee>> assignees(String societyId);
}

int _byPinnedThenNewest(Notice a, Notice b) =>
    a.pinned != b.pinned ? (a.pinned ? -1 : 1) : b.publishedAt.compareTo(a.publishedAt);

class SupabaseCommunityRepository implements CommunityRepository {
  SupabaseCommunityRepository(this._db);
  final SupabaseClient _db;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    } on StorageException catch (e) {
      throw SocietyRepositoryException(e.message);
    }
  }

  @override
  Stream<List<Notice>> watchNotices(String societyId) => _db
      .from('notices')
      .stream(primaryKey: ['id'])
      .eq('society_id', societyId)
      .order('published_at')
      .limit(100)
      .map((rows) => [for (final r in rows) Notice.fromJson(r)]..sort(_byPinnedThenNewest));

  @override
  Future<Set<String>> readNoticeIds() =>
      _guard(() async => {for (final r in await _db.from('notice_reads').select('notice_id')) r['notice_id'] as String});

  @override
  Future<void> markRead(String noticeId) => _guard(() async {
        await _db.from('notice_reads').upsert({'notice_id': noticeId}, ignoreDuplicates: true);
      });

  @override
  Future<void> publish(String societyId, NewNotice n) => _guard(() async {
        final row = await _db
            .from('notices')
            .insert({
              'society_id': societyId,
              'title': n.title,
              'body': n.body,
              'is_emergency': n.emergency,
              'pinned': n.pinned || n.emergency,
              'audience_blocks': n.emergency ? null : n.blocks,
              'audience_roles': n.emergency ? null : n.roles?.map((r) => r.name).toList(),
            })
            .select('id')
            .single();
        unawaited(_db.functions
            .invoke('broadcast-notice', body: {'notice_id': row['id']})
            .then((_) {}, onError: (Object e) => debugPrint('broadcast-notice failed: $e')));
      });

  @override
  Future<Map<String, NoticeStats>> noticeStats(String societyId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('notice_stats', params: {'p_society': societyId});
        return {
          for (final r in rows.cast<Map<String, dynamic>>())
            r['notice_id'] as String: NoticeStats(audience: r['audience_count'] as int, read: r['read_count'] as int),
        };
      });

  @override
  Future<List<Block>> blocks(String societyId) => _guard(() async => [
        for (final r in await _db.from('blocks').select('id, name').eq('society_id', societyId).order('name'))
          Block(r['id'] as String, r['name'] as String),
      ]);

  @override
  Future<List<TicketCategory>> categories(String societyId) => _guard(() async => [
        for (final r in await _db.from('ticket_categories').select().eq('society_id', societyId).eq('active', true).order('name'))
          TicketCategory(id: r['id'] as String, name: r['name'] as String, slaHours: r['sla_hours'] as int),
      ]);

  @override
  Stream<List<Ticket>> watchTickets(String societyId) async* {
    final labels = {
      for (final r in await _db.from('units').select('id, number, blocks(name)').eq('society_id', societyId))
        r['id'] as String:
            (r['blocks'] as Map?)?['name'] == null ? r['number'] as String : '${r['blocks']['name']}-${r['number']}',
    };
    yield* _db
        .from('tickets')
        .stream(primaryKey: ['id'])
        .eq('society_id', societyId)
        .order('created_at')
        .limit(200)
        .map((rows) => [for (final r in rows) Ticket.fromJson(r, unitLabel: labels[r['unit_id']])]);
  }

  @override
  Future<Ticket> raise(String societyId,
          {String? unitId, required String categoryId, required String description, String? location, List<List<int>> photos = const []}) =>
      _guard(() async {
        final row = await _db
            .from('tickets')
            .insert({
              'society_id': societyId,
              'unit_id': unitId,
              'category_id': categoryId,
              'category': '',
              'description': description,
              'location': location,
              'raised_by': _db.auth.currentUser?.id,
            })
            .select()
            .single();
        final id = row['id'] as String;
        if (photos.isNotEmpty) {
          final paths = <String>[];
          for (var i = 0; i < photos.length && i < 3; i++) {
            final path = '$societyId/$id/${i + 1}.jpg';
            await _db.storage.from('ticket-photos').uploadBinary(path, Uint8List.fromList(photos[i]),
                fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
            paths.add(path);
          }
          await _db.rpc<void>('attach_ticket_photos', params: {'p_ticket': id, 'p_paths': paths});
        }
        return Ticket.fromJson(row);
      });

  @override
  /// Authors are shown as "you" or not: residents cannot read other people's
  /// profiles, and do not need to (the screen says "society office").
  @override
  Future<List<TicketComment>> comments(String ticketId) => _guard(() async {
        final me = _db.auth.currentUser?.id;
        return [
          for (final r in await _db
              .from('ticket_comments')
              .select('body, kind, created_at, author_id')
              .eq('ticket_id', ticketId)
              .order('created_at'))
            TicketComment(
              body: r['body'] as String,
              event: r['kind'] == 'event',
              createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
              authorName: r['author_id'] == me ? 'me' : null,
            ),
        ];
      });

  @override
  Future<void> comment(String ticketId, String body) =>
      _guard(() => _db.from('ticket_comments').insert({'ticket_id': ticketId, 'body': body}));

  @override
  Future<void> act(String ticketId, TicketAction action, {String? note, String? assignee, int? rating}) => _guard(() =>
      _db.rpc<void>('ticket_action', params: {
        'p_ticket': ticketId,
        'p_action': action.name,
        'p_note': note,
        'p_assignee': assignee,
        'p_rating': rating,
      }));

  @override
  // memberships and profiles both point at auth.users, so PostgREST cannot
  // join them: two queries. (The committee may read members' profiles.)
  @override
  Future<List<Assignee>> assignees(String societyId) => _guard(() async {
        final ids = <String>{
          for (final r in await _db
              .from('memberships')
              .select('user_id')
              .eq('society_id', societyId)
              .eq('status', 'active')
              .inFilter('role', ['manager', 'committee', 'admin']))
            r['user_id'] as String,
        };
        if (ids.isEmpty) return const <Assignee>[];
        final names = {
          for (final r in await _db.from('profiles').select('id, full_name').inFilter('id', ids.toList()))
            r['id'] as String: r['full_name'] as String?,
        };
        return [for (final id in ids) Assignee(id, names[id] ?? 'Committee member')];
      });
}

/// In-memory version for demo mode and tests, with the same rules.
class DemoCommunityRepository implements CommunityRepository {
  DemoCommunityRepository({this.me = 'demo-me', this.manager = true});

  /// The signed-in person in the demo, and whether they act as committee.
  final String me;
  bool manager;

  final List<Notice> notices = [];
  final Set<String> _read = {};
  final List<Ticket> tickets = [];
  final Map<String, List<TicketComment>> _comments = {};
  final _changes = StreamController<void>.broadcast();

  static const demoCategories = [
    TicketCategory(id: 'cat-lift', name: 'Lift', slaHours: 4),
    TicketCategory(id: 'cat-plumbing', name: 'Plumbing', slaHours: 24),
    TicketCategory(id: 'cat-electrical', name: 'Electrical', slaHours: 24),
    TicketCategory(id: 'cat-housekeeping', name: 'Housekeeping', slaHours: 24),
    TicketCategory(id: 'cat-other', name: 'Other', slaHours: 72),
  ];

  Stream<T> _watch<T>(T Function() snapshot) async* {
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<List<Notice>> watchNotices(String societyId) => _watch(() => List.of(notices)..sort(_byPinnedThenNewest));

  @override
  Future<Set<String>> readNoticeIds() async => Set.of(_read);

  @override
  Future<void> markRead(String noticeId) async => _read.add(noticeId);

  @override
  Future<void> publish(String societyId, NewNotice n) async {
    if (!manager) throw const SocietyRepositoryException('only the committee or manager can send notices');
    if (n.title.trim().isEmpty) throw const SocietyRepositoryException('a notice needs a title');
    notices.add(Notice(
      id: newUuid(),
      title: n.title.trim(),
      body: n.body.trim(),
      publishedAt: DateTime.now(),
      emergency: n.emergency,
      pinned: n.pinned || n.emergency,
      audienceBlocks: n.emergency ? null : n.blocks,
      audienceRoles: n.emergency ? null : n.roles,
    ));
    _changes.add(null);
  }

  @override
  Future<Map<String, NoticeStats>> noticeStats(String societyId) async =>
      {for (final n in notices) n.id: NoticeStats(audience: 40, read: _read.contains(n.id) ? 1 : 0)};

  @override
  Future<List<Block>> blocks(String societyId) async => const [Block('block-a', 'A'), Block('block-b', 'B')];

  @override
  Future<List<TicketCategory>> categories(String societyId) async => demoCategories;

  @override
  Stream<List<Ticket>> watchTickets(String societyId) =>
      _watch(() => List.of(tickets)..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Future<Ticket> raise(String societyId,
      {String? unitId, required String categoryId, required String description, String? location, List<List<int>> photos = const []}) async {
    if (description.trim().isEmpty) throw const SocietyRepositoryException('describe the problem');
    final cat = demoCategories.firstWhere((c) => c.id == categoryId);
    final now = DateTime.now();
    final t = Ticket(
      id: newUuid(),
      number: tickets.length + 1,
      category: cat.name,
      description: description.trim(),
      status: TicketStatus.open,
      createdAt: now,
      slaDueAt: now.add(Duration(hours: cat.slaHours)),
      unitId: unitId,
      unitLabel: unitId == null ? null : 'A-101',
      location: location,
      raisedBy: me,
      photoPaths: [for (var i = 0; i < photos.length && i < 3; i++) '$societyId/x/${i + 1}.jpg'],
    );
    tickets.add(t);
    _changes.add(null);
    return t;
  }

  @override
  Future<List<TicketComment>> comments(String ticketId) async => List.of(_comments[ticketId] ?? const []);

  @override
  Future<void> comment(String ticketId, String body) async {
    final t = tickets.firstWhere((t) => t.id == ticketId);
    if (t.status == TicketStatus.closed) throw const SocietyRepositoryException('this complaint is closed');
    _comments.putIfAbsent(ticketId, () => []).add(TicketComment(body: body, createdAt: DateTime.now(), authorName: 'me'));
    _changes.add(null);
  }

  void _event(String ticketId, String text) =>
      _comments.putIfAbsent(ticketId, () => []).add(TicketComment(body: text, createdAt: DateTime.now(), event: true));

  @override
  Future<void> act(String ticketId, TicketAction action, {String? note, String? assignee, int? rating}) async {
    final i = tickets.indexWhere((t) => t.id == ticketId);
    final t = tickets[i];
    final owner = t.raisedBy == me;
    TicketStatus next;
    switch (action) {
      case TicketAction.assign:
        if (!manager) throw const SocietyRepositoryException('only the committee or manager can assign');
        next = TicketStatus.assigned;
      case TicketAction.start:
        if (!(manager || t.assignedTo == me)) throw const SocietyRepositoryException('only the assignee or the committee can start work');
        if (t.status != TicketStatus.assigned) throw SocietyRepositoryException('cannot start a complaint that is ${t.status.name}');
        next = TicketStatus.inProgress;
      case TicketAction.resolve:
        if (!(manager || t.assignedTo == me)) throw const SocietyRepositoryException('only the assignee or the committee can resolve');
        if (!t.status.active) throw SocietyRepositoryException('cannot resolve a complaint that is ${t.status.name}');
        next = TicketStatus.resolved;
      case TicketAction.close:
        if (!owner) throw const SocietyRepositoryException('only the resident who raised it can confirm it is fixed');
        if (t.status != TicketStatus.resolved) throw SocietyRepositoryException('cannot close a complaint that is ${t.status.name}');
        if (rating != null && (rating < 1 || rating > 5)) throw const SocietyRepositoryException('rating must be 1 to 5');
        next = TicketStatus.closed;
      case TicketAction.reopen:
        if (!owner) throw const SocietyRepositoryException('only the resident who raised it can reopen it');
        if (t.status != TicketStatus.resolved) throw SocietyRepositoryException('cannot reopen a complaint that is ${t.status.name}');
        if ((note ?? '').trim().isEmpty) throw const SocietyRepositoryException('say what is still wrong');
        next = TicketStatus.reopened;
    }
    final cat = demoCategories.where((c) => c.name == t.category).firstOrNull;
    tickets[i] = Ticket(
      id: t.id,
      number: t.number,
      category: t.category,
      description: t.description,
      status: next,
      createdAt: t.createdAt,
      slaDueAt: next == TicketStatus.reopened ? DateTime.now().add(Duration(hours: cat?.slaHours ?? 72)) : t.slaDueAt,
      unitId: t.unitId,
      unitLabel: t.unitLabel,
      location: t.location,
      assignedTo: action == TicketAction.assign ? assignee : t.assignedTo,
      raisedBy: t.raisedBy,
      rating: action == TicketAction.close ? rating : t.rating,
      photoPaths: t.photoPaths,
    );
    _event(ticketId, switch (action) {
      TicketAction.assign => 'assigned',
      TicketAction.start => 'work started',
      TicketAction.resolve => 'resolved${note == null || note.isEmpty ? '' : ': $note'}',
      TicketAction.close => 'confirmed fixed${rating == null ? '' : ' ($rating/5)'}',
      TicketAction.reopen => 'reopened: $note',
    });
    _changes.add(null);
  }

  @override
  Future<List<Assignee>> assignees(String societyId) async => [Assignee(me, 'You'), const Assignee('demo-manager', 'Society manager')];
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) return SupabaseCommunityRepository(Supabase.instance.client);
  return DemoCommunityRepository();
});
