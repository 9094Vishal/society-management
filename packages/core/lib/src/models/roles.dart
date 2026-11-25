/// Roles for the pilot. Mirrors the `member_role` enum in
/// supabase/migrations. FR-PLAT-02 lists 13 standard roles; the rest are
/// added after the pilot.
enum MemberRole {
  owner,
  tenant,
  family,
  guard,
  manager,
  committee,
  admin;

  bool get isResident => this == owner || this == tenant || this == family;
  bool get canManageSociety => this == manager || this == committee || this == admin;

  static MemberRole parse(String value) =>
      MemberRole.values.firstWhere((r) => r.name == value);
}
