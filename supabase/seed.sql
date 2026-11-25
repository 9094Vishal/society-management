-- Demo data for a development project. Never run against production.
-- Users are created by logging in with OTP; then link them with:
--   insert into memberships (society_id, unit_id, user_id, role, status)
--   values ('aaaaaaaa-0000-0000-0000-000000000001', '<unit id>', '<auth user id>', 'owner', 'active');
insert into societies (id, name, legal_name, entity_type, state_code, city)
values ('aaaaaaaa-0000-0000-0000-000000000001', 'Green Meadows', 'Green Meadows Co-operative Housing Society Ltd',
        'cooperative_society', 'MH', 'Pune');

insert into blocks (society_id, name)
select 'aaaaaaaa-0000-0000-0000-000000000001', b from unnest(array['A', 'B']) b;

insert into units (society_id, block_id, number, floor, carpet_area_sqft, unit_type)
select b.society_id, b.id, b.name || '-' || f || lpad(n::text, 2, '0'), f, 650 + 100 * (n % 3), '2BHK'
from blocks b, generate_series(1, 5) f, generate_series(1, 4) n
where b.society_id = 'aaaaaaaa-0000-0000-0000-000000000001';

insert into gates (society_id, name, kind) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Main gate', 'main'),
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Service gate', 'service');

select seed_chart_of_accounts('aaaaaaaa-0000-0000-0000-000000000001');

insert into billing_heads (society_id, name, method, rate_paise, income_account_id)
select 'aaaaaaaa-0000-0000-0000-000000000001', 'Maintenance', 'per_sqft', 300, id
from accounts where society_id = 'aaaaaaaa-0000-0000-0000-000000000001' and code = '4100';
