-- PASABAYGO Initial PostgreSQL Schema, RLS, Triggers, RPCs, and Storage
-- Covers: profiles, rider_profiles, service_requests, rider_assignments,
-- task_updates, schedules, payments, notifications, reviews, pricing_rules,
-- delivery_proofs, activity_logs, saved_addresses, system_settings, support_tickets

create extension if not exists pgcrypto;

-- Private schema for SECURITY DEFINER helpers (never exposed via PostgREST)
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

-- ============================================================================
-- 1. CORE TABLES
-- ============================================================================

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'customer' check (role in ('customer', 'rider', 'admin')),
  full_name text not null default '',
  email text not null unique,
  phone_number text not null default '',
  home_address text not null default '',
  avatar_url text,
  auth_provider text not null default 'Email',
  default_payment_method text not null default 'Cash on Delivery',
  role_title text not null default 'Operations Administrator',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_profiles_role on public.profiles(role);
create index if not exists idx_profiles_email on public.profiles(email);

create table if not exists public.rider_profiles (
  id uuid primary key references public.profiles(id) on delete cascade,
  approval_status text not null default 'pending_verification'
    check (approval_status in ('pending_verification', 'approved', 'rejected', 'suspended')),
  availability text not null default 'offline'
    check (availability in ('available', 'busy', 'offline')),
  vehicle_type text not null default 'Motorcycle',
  plate_number text not null default 'PENDING',
  vehicle_color text not null default '',
  license_number text not null default '',
  vehicle_approval_status text not null default 'Pending Review'
    check (vehicle_approval_status in ('Pending Review', 'Pending Admin Approval', 'Approved', 'Rejected')),
  rating numeric(3, 2) not null default 5.00,
  completed_deliveries integer not null default 0,
  total_earnings numeric(12, 2) not null default 0.00,
  paid_earnings numeric(12, 2) not null default 0.00,
  current_lat double precision,
  current_lng double precision,
  location_updated_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_rider_profiles_approval on public.rider_profiles(approval_status);
create index if not exists idx_rider_profiles_availability on public.rider_profiles(availability);

create table if not exists public.saved_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  label text not null,
  address text not null,
  latitude double precision,
  longitude double precision,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_saved_addresses_user_id on public.saved_addresses(user_id);

create table if not exists public.pricing_rules (
  id text primary key,
  name text not null,
  request_type text not null check (request_type in ('local_delivery', 'errand_service')),
  base_fee numeric(10, 2) not null check (base_fee >= 0),
  distance_fee_per_km numeric(10, 2) not null default 0 check (distance_fee_per_km >= 0),
  size_surcharge numeric(10, 2) not null default 0 check (size_surcharge >= 0),
  additional_charge numeric(10, 2) not null default 0 check (additional_charge >= 0),
  is_enabled boolean not null default true,
  zone_name text not null default 'Metro Manila Core',
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);

create table if not exists public.system_settings (
  key text primary key,
  value jsonb not null,
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);

create sequence if not exists public.request_code_seq start with 1001;

create table if not exists public.service_requests (
  id text primary key default ('PBG-2026-' || nextval('public.request_code_seq')::text),
  customer_id uuid not null references public.profiles(id) on delete restrict,
  rider_id uuid references public.rider_profiles(id) on delete set null,
  request_type text not null check (request_type in ('local_delivery', 'errand_service')),
  service_name text not null,
  status text not null default 'pending' check (status in (
    'pending', 'under_review', 'approved', 'rider_assigned',
    'rider_accepted', 'in_progress', 'completed', 'cancelled'
  )),
  granular_status text not null default 'assigned' check (granular_status in (
    'assigned', 'accepted', 'arrived_at_pickup', 'picked_up',
    'in_progress', 'out_for_delivery', 'arrived_at_destination',
    'completed', 'declined', 'cancelled', 'failed'
  )),
  pickup_address text not null,
  pickup_lat double precision,
  pickup_lng double precision,
  destination_address text not null,
  destination_lat double precision,
  destination_lng double precision,
  scheduled_date date not null,
  scheduled_time_slot text not null,
  delivery_fee numeric(10, 2) not null check (delivery_fee >= 0),
  service_charge numeric(10, 2) not null default 0 check (service_charge >= 0),
  total_estimated_amount numeric(10, 2) not null check (total_estimated_amount >= 0),
  payment_method text not null default 'Cash on Delivery',
  customer_name text not null,
  customer_phone text not null,
  recipient_name text,
  recipient_contact text,
  item_category text,
  item_description text,
  package_size text,
  store_name text,
  items_list text,
  estimated_budget numeric(10, 2),
  special_instructions text,
  image_url text,
  cancellation_reason text,
  decline_reason text,
  has_review boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  completed_at timestamptz
);

create index if not exists idx_service_requests_customer_id on public.service_requests(customer_id);
create index if not exists idx_service_requests_rider_id on public.service_requests(rider_id);
create index if not exists idx_service_requests_status on public.service_requests(status);
create index if not exists idx_service_requests_created_at on public.service_requests(created_at desc);

create table if not exists public.rider_assignments (
  id uuid primary key default gen_random_uuid(),
  request_id text not null references public.service_requests(id) on delete cascade,
  rider_id uuid not null references public.rider_profiles(id) on delete cascade,
  assigned_by uuid references public.profiles(id) on delete set null,
  status text not null default 'assigned'
    check (status in ('assigned', 'accepted', 'declined', 'cancelled', 'completed')),
  decline_reason text,
  assigned_at timestamptz not null default now(),
  responded_at timestamptz,
  completed_at timestamptz
);

-- Prevent conflicting active assignments for the same request
create unique index if not exists idx_unique_active_assignment_per_request
  on public.rider_assignments(request_id)
  where status in ('assigned', 'accepted');
create index if not exists idx_rider_assignments_rider_id on public.rider_assignments(rider_id);

create table if not exists public.task_updates (
  id uuid primary key default gen_random_uuid(),
  request_id text not null references public.service_requests(id) on delete cascade,
  actor_id uuid references public.profiles(id) on delete set null,
  previous_status text,
  new_status text not null,
  granular_status text,
  notes text,
  latitude double precision,
  longitude double precision,
  created_at timestamptz not null default now()
);

create index if not exists idx_task_updates_request_id on public.task_updates(request_id, created_at desc);

create table if not exists public.schedules (
  id uuid primary key default gen_random_uuid(),
  rider_id uuid not null references public.rider_profiles(id) on delete cascade,
  request_id text references public.service_requests(id) on delete set null,
  title text not null,
  scheduled_date date not null,
  time_slot text not null,
  status text not null default 'scheduled'
    check (status in ('scheduled', 'active', 'completed', 'cancelled')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_schedules_rider_date on public.schedules(rider_id, scheduled_date);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  request_id text references public.service_requests(id) on delete set null,
  customer_id uuid references public.profiles(id) on delete set null,
  rider_id uuid references public.rider_profiles(id) on delete set null,
  payment_type text not null default 'customer_charge'
    check (payment_type in ('customer_charge', 'rider_payout')),
  amount numeric(10, 2) not null check (amount >= 0),
  method text not null,
  status text not null default 'pending'
    check (status in ('pending', 'paid', 'failed', 'refunded')),
  reference_no text,
  processed_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  paid_at timestamptz
);

create index if not exists idx_payments_request_id on public.payments(request_id);
create index if not exists idx_payments_customer_id on public.payments(customer_id);
create index if not exists idx_payments_rider_id on public.payments(rider_id);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete cascade,
  target_role text not null default 'customer'
    check (target_role in ('customer', 'rider', 'admin')),
  title text not null,
  body text not null,
  type text not null default 'system',
  request_id text references public.service_requests(id) on delete set null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user_id on public.notifications(user_id, created_at desc);
create index if not exists idx_notifications_target_role on public.notifications(target_role, created_at desc);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  request_id text not null unique references public.service_requests(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  rider_id uuid references public.rider_profiles(id) on delete set null,
  rating integer not null check (rating between 1 and 5),
  comment text not null default '',
  reported_issue text,
  admin_response text,
  is_resolved boolean not null default false,
  resolved_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_reviews_rider_id on public.reviews(rider_id);
create index if not exists idx_reviews_customer_id on public.reviews(customer_id);

create table if not exists public.delivery_proofs (
  id uuid primary key default gen_random_uuid(),
  request_id text not null references public.service_requests(id) on delete cascade,
  rider_id uuid not null references public.rider_profiles(id) on delete cascade,
  proof_type text not null check (proof_type in ('pickup', 'receipt', 'completion', 'package')),
  storage_path text not null,
  public_url text not null,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists idx_delivery_proofs_request_id on public.delivery_proofs(request_id);

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  actor_role text not null,
  action text not null,
  entity_type text not null,
  entity_id text,
  details text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_activity_logs_created_at on public.activity_logs(created_at desc);

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  user_role text not null check (user_role in ('customer', 'rider', 'admin')),
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open', 'in_review', 'resolved')),
  admin_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_support_tickets_user_id on public.support_tickets(user_id);

-- ============================================================================
-- 2. PRIVATE SECURITY HELPERS (Never exposed in public schema)
-- ============================================================================

create or replace function private.current_user_role()
returns text
language sql
stable
security definer
set search_path = public, auth
as $$
  select role from public.profiles where id = auth.uid() and is_active = true;
$$;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, auth
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_active = true
  );
$$;

create or replace function private.is_approved_rider()
returns boolean
language sql
stable
security definer
set search_path = public, auth
as $$
  select exists (
    select 1
    from public.profiles p
    join public.rider_profiles rp on rp.id = p.id
    where p.id = auth.uid()
      and p.role = 'rider'
      and p.is_active = true
      and rp.is_active = true
      and rp.approval_status = 'approved'
  );
$$;

-- ============================================================================
-- 3. TRIGGERS (Auto-create profile on signup, protect role/is_active, updated_at)
-- ============================================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger trg_rider_profiles_updated_at
  before update on public.rider_profiles
  for each row execute function public.set_updated_at();

create trigger trg_service_requests_updated_at
  before update on public.service_requests
  for each row execute function public.set_updated_at();

create trigger trg_schedules_updated_at
  before update on public.schedules
  for each row execute function public.set_updated_at();

create trigger trg_reviews_updated_at
  before update on public.reviews
  for each row execute function public.set_updated_at();

create trigger trg_support_tickets_updated_at
  before update on public.support_tickets
  for each row execute function public.set_updated_at();

-- Prevent non-admin users from escalating their own role or is_active flag
create or replace function private.protect_profile_privileged_columns()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not private.is_admin() and auth.uid() is not null then
    new.role := old.role;
    new.is_active := old.is_active;
    new.role_title := old.role_title;
  end if;
  return new;
end;
$$;

create trigger trg_protect_profile_columns
  before update on public.profiles
  for each row execute function private.protect_profile_privileged_columns();

-- Prevent non-admin riders from self-approving or altering earnings/ratings
create or replace function private.protect_rider_privileged_columns()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not private.is_admin() and auth.uid() is not null then
    new.approval_status := old.approval_status;
    new.is_active := old.is_active;
    new.rating := old.rating;
    new.completed_deliveries := old.completed_deliveries;
    new.total_earnings := old.total_earnings;
    new.paid_earnings := old.paid_earnings;
    if new.vehicle_type is distinct from old.vehicle_type
       or new.plate_number is distinct from old.plate_number
       or new.vehicle_color is distinct from old.vehicle_color
       or new.license_number is distinct from old.license_number then
      new.vehicle_approval_status := 'Pending Admin Approval';
    else
      new.vehicle_approval_status := old.vehicle_approval_status;
    end if;
  end if;
  return new;
end;
$$;

create trigger trg_protect_rider_columns
  before update on public.rider_profiles
  for each row execute function private.protect_rider_privileged_columns();

-- Automatically provision profile (and pending rider_profile if requested) on auth.users insert.
-- Never allows self-registration as 'admin'.
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  requested_role text;
  safe_role text;
  v_full_name text;
  v_phone text;
  v_address text;
  v_auth_provider text;
begin
  requested_role := coalesce(new.raw_user_meta_data->>'role', 'customer');
  if requested_role = 'rider' then
    safe_role := 'rider';
  else
    safe_role := 'customer';
  end if;

  v_full_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    nullif(trim(new.raw_user_meta_data->>'name'), ''),
    split_part(coalesce(new.email, ''), '@', 1)
  );
  v_phone := coalesce(new.raw_user_meta_data->>'phone_number', '');
  v_address := coalesce(new.raw_user_meta_data->>'home_address', '');
  v_auth_provider := case
    when coalesce(new.raw_app_meta_data->>'provider', 'email') = 'google' then 'Google'
    else 'Email'
  end;

  insert into public.profiles (
    id, role, full_name, email, phone_number, home_address, avatar_url, auth_provider
  ) values (
    new.id,
    safe_role,
    v_full_name,
    coalesce(new.email, ''),
    v_phone,
    v_address,
    new.raw_user_meta_data->>'avatar_url',
    v_auth_provider
  )
  on conflict (id) do nothing;

  if safe_role = 'rider' then
    insert into public.rider_profiles (
      id,
      approval_status,
      availability,
      vehicle_type,
      plate_number,
      vehicle_color,
      license_number,
      vehicle_approval_status
    ) values (
      new.id,
      'pending_verification',
      'offline',
      coalesce(nullif(new.raw_user_meta_data->>'vehicle_type', ''), 'Motorcycle'),
      coalesce(nullif(new.raw_user_meta_data->>'plate_number', ''), 'PENDING'),
      coalesce(new.raw_user_meta_data->>'vehicle_color', ''),
      coalesce(new.raw_user_meta_data->>'license_number', ''),
      'Pending Review'
    )
    on conflict (id) do nothing;
  end if;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- ============================================================================
-- 4. ENABLE ROW LEVEL SECURITY & POLICIES
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.rider_profiles enable row level security;
alter table public.saved_addresses enable row level security;
alter table public.pricing_rules enable row level security;
alter table public.system_settings enable row level security;
alter table public.service_requests enable row level security;
alter table public.rider_assignments enable row level security;
alter table public.task_updates enable row level security;
alter table public.schedules enable row level security;
alter table public.payments enable row level security;
alter table public.notifications enable row level security;
alter table public.reviews enable row level security;
alter table public.delivery_proofs enable row level security;
alter table public.activity_logs enable row level security;
alter table public.support_tickets enable row level security;

-- profiles
create policy "Users can view own profile, riders assigned to their requests, or admins view all"
  on public.profiles for select to authenticated
  using (
    (select auth.uid()) = id
    or private.is_admin()
    or exists (
      select 1 from public.service_requests sr
      where (sr.customer_id = (select auth.uid()) and sr.rider_id = profiles.id)
         or (sr.rider_id = (select auth.uid()) and sr.customer_id = profiles.id)
    )
  );

create policy "Users can update own profile or admins update any"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id or private.is_admin())
  with check ((select auth.uid()) = id or private.is_admin());

-- rider_profiles
create policy "Riders view own, customers view assigned rider, admins view all"
  on public.rider_profiles for select to authenticated
  using (
    (select auth.uid()) = id
    or private.is_admin()
    or exists (
      select 1 from public.service_requests sr
      where sr.customer_id = (select auth.uid()) and sr.rider_id = rider_profiles.id
    )
  );

create policy "Riders update own profile or admins update any"
  on public.rider_profiles for update to authenticated
  using ((select auth.uid()) = id or private.is_admin())
  with check ((select auth.uid()) = id or private.is_admin());

-- saved_addresses
create policy "Users manage own saved addresses"
  on public.saved_addresses for all to authenticated
  using ((select auth.uid()) = user_id or private.is_admin())
  with check ((select auth.uid()) = user_id or private.is_admin());

-- pricing_rules
create policy "Authenticated users can read pricing rules"
  on public.pricing_rules for select to authenticated
  using (true);

create policy "Admins manage pricing rules"
  on public.pricing_rules for all to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- system_settings
create policy "Authenticated users can read system settings"
  on public.system_settings for select to authenticated
  using (true);

create policy "Admins manage system settings"
  on public.system_settings for all to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- service_requests
create policy "Customers view own, riders view assigned, admins view all"
  on public.service_requests for select to authenticated
  using (
    (select auth.uid()) = customer_id
    or (select auth.uid()) = rider_id
    or private.is_admin()
  );

create policy "Customers create own service requests"
  on public.service_requests for insert to authenticated
  with check (
    (select auth.uid()) = customer_id
    and status = 'pending'
    and rider_id is null
  );

create policy "Admins can update any service request"
  on public.service_requests for update to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- rider_assignments
create policy "Riders view own assignments, customers view for own requests, admins view all"
  on public.rider_assignments for select to authenticated
  using (
    (select auth.uid()) = rider_id
    or private.is_admin()
    or exists (
      select 1 from public.service_requests sr
      where sr.id = rider_assignments.request_id and sr.customer_id = (select auth.uid())
    )
  );

create policy "Admins manage assignments"
  on public.rider_assignments for all to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- task_updates
create policy "Participants and admins view task updates"
  on public.task_updates for select to authenticated
  using (
    private.is_admin()
    or exists (
      select 1 from public.service_requests sr
      where sr.id = task_updates.request_id
        and (sr.customer_id = (select auth.uid()) or sr.rider_id = (select auth.uid()))
    )
  );

-- schedules
create policy "Riders manage own schedules, admins manage all"
  on public.schedules for all to authenticated
  using ((select auth.uid()) = rider_id or private.is_admin())
  with check ((select auth.uid()) = rider_id or private.is_admin());

-- payments
create policy "Users view own payments, admins manage all"
  on public.payments for select to authenticated
  using (
    (select auth.uid()) = customer_id
    or (select auth.uid()) = rider_id
    or private.is_admin()
  );

create policy "Admins manage payments"
  on public.payments for all to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- notifications
create policy "Users view own notifications or role notifications for admins"
  on public.notifications for select to authenticated
  using (
    (select auth.uid()) = user_id
    or (target_role = 'admin' and private.is_admin())
  );

create policy "Users mark own notifications read or admins update"
  on public.notifications for update to authenticated
  using ((select auth.uid()) = user_id or (target_role = 'admin' and private.is_admin()))
  with check ((select auth.uid()) = user_id or (target_role = 'admin' and private.is_admin()));

create policy "Users delete own notifications"
  on public.notifications for delete to authenticated
  using ((select auth.uid()) = user_id or (target_role = 'admin' and private.is_admin()));

-- reviews
create policy "Participants and admins view reviews"
  on public.reviews for select to authenticated
  using (
    (select auth.uid()) = customer_id
    or (select auth.uid()) = rider_id
    or private.is_admin()
  );

create policy "Admins update reviews"
  on public.reviews for update to authenticated
  using (private.is_admin())
  with check (private.is_admin());

-- delivery_proofs
create policy "Participants and admins view delivery proofs"
  on public.delivery_proofs for select to authenticated
  using (
    private.is_admin()
    or (select auth.uid()) = rider_id
    or exists (
      select 1 from public.service_requests sr
      where sr.id = delivery_proofs.request_id and sr.customer_id = (select auth.uid())
    )
  );

create policy "Approved riders insert own delivery proofs"
  on public.delivery_proofs for insert to authenticated
  with check (
    (select auth.uid()) = rider_id
    and private.is_approved_rider()
    and exists (
      select 1 from public.service_requests sr
      where sr.id = delivery_proofs.request_id and sr.rider_id = (select auth.uid())
    )
  );

-- activity_logs
create policy "Admins view and insert activity logs"
  on public.activity_logs for select to authenticated
  using (private.is_admin());

create policy "Admins insert activity logs"
  on public.activity_logs for insert to authenticated
  with check (private.is_admin());

-- support_tickets
create policy "Users manage own support tickets, admins manage all"
  on public.support_tickets for all to authenticated
  using ((select auth.uid()) = user_id or private.is_admin())
  with check ((select auth.uid()) = user_id or private.is_admin());

-- ============================================================================
-- 5. TRANSACTIONAL WORKFLOW RPC FUNCTIONS
-- ============================================================================

create or replace function public.approve_or_reject_request(
  p_request_id text,
  p_approve boolean,
  p_reason text default null
)
returns public.service_requests
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
  v_prev_status text;
  v_new_status text;
begin
  if not private.is_admin() then
    raise exception 'Only administrators can approve or reject requests';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if v_req.status not in ('pending', 'under_review') then
    raise exception 'Request % cannot be reviewed from status %', p_request_id, v_req.status;
  end if;

  v_prev_status := v_req.status;
  v_new_status := case when p_approve then 'approved' else 'cancelled' end;

  update public.service_requests
  set status = v_new_status,
      cancellation_reason = case when not p_approve then coalesce(nullif(trim(p_reason), ''), 'Rejected by Administrator') else null end
  where id = p_request_id
  returning * into v_req;

  insert into public.task_updates (request_id, actor_id, previous_status, new_status, notes)
  values (p_request_id, auth.uid(), v_prev_status, v_new_status, coalesce(p_reason, case when p_approve then 'Approved by admin' else 'Rejected by admin' end));

  insert into public.notifications (user_id, target_role, title, body, type, request_id)
  values (
    v_req.customer_id,
    'customer',
    case when p_approve then 'Request Approved' else 'Request Rejected' end,
    case when p_approve
      then 'Your request ' || p_request_id || ' has been approved. A rider will be assigned shortly.'
      else 'Your request ' || p_request_id || ' was declined: ' || coalesce(nullif(trim(p_reason), ''), 'Rejected by Administrator')
    end,
    'request_update',
    p_request_id
  );

  insert into public.activity_logs (actor_id, actor_role, action, entity_type, entity_id, details)
  values (
    auth.uid(),
    'admin',
    case when p_approve then 'Approved Request' else 'Rejected Request' end,
    'service_request',
    p_request_id,
    coalesce(p_reason, '')
  );

  return v_req;
end;
$$;

create or replace function public.assign_rider_to_request(
  p_request_id text,
  p_rider_id uuid
)
returns public.service_requests
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
  v_prev_status text;
  v_rider public.rider_profiles;
  v_rider_name text;
begin
  if not private.is_admin() then
    raise exception 'Only administrators can assign riders';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if v_req.status not in ('approved', 'pending', 'under_review') then
    raise exception 'Request % is not eligible for rider assignment (status: %)', p_request_id, v_req.status;
  end if;

  v_prev_status := v_req.status;

  select rp.* into v_rider
  from public.rider_profiles rp
  join public.profiles p on p.id = rp.id
  where rp.id = p_rider_id and p.is_active = true and rp.is_active = true;

  if not found then
    raise exception 'Rider not found or inactive';
  end if;

  if v_rider.approval_status <> 'approved' then
    raise exception 'Only approved riders can be assigned to tasks';
  end if;

  select full_name into v_rider_name from public.profiles where id = p_rider_id;

  -- Cancel any previous stale assignment
  update public.rider_assignments
  set status = 'cancelled'
  where request_id = p_request_id and status in ('assigned', 'accepted');

  insert into public.rider_assignments (request_id, rider_id, assigned_by, status)
  values (p_request_id, p_rider_id, auth.uid(), 'assigned');

  update public.service_requests
  set rider_id = p_rider_id,
      status = 'rider_assigned',
      granular_status = 'assigned'
  where id = p_request_id
  returning * into v_req;

  insert into public.task_updates (request_id, actor_id, previous_status, new_status, granular_status, notes)
  values (p_request_id, auth.uid(), v_prev_status, 'rider_assigned', 'assigned', 'Assigned to ' || coalesce(v_rider_name, 'Rider'));

  insert into public.notifications (user_id, target_role, title, body, type, request_id)
  values
    (v_req.customer_id, 'customer', 'Rider Assigned', 'Rider ' || coalesce(v_rider_name, '') || ' has been assigned to ' || p_request_id || '.', 'assignment', p_request_id),
    (p_rider_id, 'rider', 'New Task Assigned', 'You have a new ' || v_req.service_name || ' task (' || p_request_id || ').', 'assignment', p_request_id);

  insert into public.activity_logs (actor_id, actor_role, action, entity_type, entity_id, details)
  values (auth.uid(), 'admin', 'Assigned Rider', 'service_request', p_request_id, 'Assigned rider ' || p_rider_id::text);

  return v_req;
end;
$$;

create or replace function public.respond_to_assignment(
  p_request_id text,
  p_accept boolean,
  p_decline_reason text default null
)
returns public.service_requests
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
begin
  if not private.is_approved_rider() then
    raise exception 'Only approved riders can respond to assignments';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if v_req.rider_id <> auth.uid() then
    raise exception 'You are not assigned to request %', p_request_id;
  end if;

  if v_req.status <> 'rider_assigned' then
    raise exception 'Request % is not awaiting acceptance (status: %)', p_request_id, v_req.status;
  end if;

  if p_accept then
    update public.rider_assignments
    set status = 'accepted', responded_at = now()
    where request_id = p_request_id and rider_id = auth.uid() and status = 'assigned';

    update public.service_requests
    set status = 'rider_accepted', granular_status = 'accepted'
    where id = p_request_id
    returning * into v_req;

    update public.rider_profiles set availability = 'busy' where id = auth.uid();

    insert into public.schedules (rider_id, request_id, title, scheduled_date, time_slot, status)
    values (auth.uid(), p_request_id, v_req.service_name, v_req.scheduled_date, v_req.scheduled_time_slot, 'active');

    insert into public.task_updates (request_id, actor_id, previous_status, new_status, granular_status, notes)
    values (p_request_id, auth.uid(), 'rider_assigned', 'rider_accepted', 'accepted', 'Rider accepted assignment');

    insert into public.notifications (user_id, target_role, title, body, type, request_id)
    values (v_req.customer_id, 'customer', 'Rider Accepted', 'Your rider has accepted request ' || p_request_id || '.', 'task_update', p_request_id);
  else
    update public.rider_assignments
    set status = 'declined',
        decline_reason = coalesce(nullif(trim(p_decline_reason), ''), 'Declined by rider'),
        responded_at = now()
    where request_id = p_request_id and rider_id = auth.uid() and status = 'assigned';

    -- Return request to 'approved' so Admin can re-assign another rider!
    update public.service_requests
    set rider_id = null,
        status = 'approved',
        granular_status = 'declined',
        decline_reason = coalesce(nullif(trim(p_decline_reason), ''), 'Declined by rider')
    where id = p_request_id
    returning * into v_req;

    insert into public.task_updates (request_id, actor_id, previous_status, new_status, granular_status, notes)
    values (p_request_id, auth.uid(), 'rider_assigned', 'approved', 'declined', coalesce(p_decline_reason, 'Declined by rider'));

    insert into public.notifications (user_id, target_role, title, body, type, request_id)
    values (null, 'admin', 'Rider Declined Task', 'Task ' || p_request_id || ' was declined and needs re-assignment.', 'assignment', p_request_id);
  end if;

  return v_req;
end;
$$;

create or replace function public.update_delivery_progress(
  p_request_id text,
  p_granular_status text,
  p_notes text default null,
  p_lat double precision default null,
  p_lng double precision default null
)
returns public.service_requests
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
  v_prev_status text;
  v_new_status text;
  v_rider_share numeric(10, 2);
begin
  if not private.is_approved_rider() then
    raise exception 'Only approved riders can update delivery progress';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if v_req.rider_id <> auth.uid() then
    raise exception 'You are not assigned to request %', p_request_id;
  end if;

  if v_req.status in ('completed', 'cancelled') then
    raise exception 'Cannot update terminal request %', p_request_id;
  end if;

  v_prev_status := v_req.status;

  if p_granular_status in ('arrived_at_pickup', 'picked_up', 'in_progress', 'out_for_delivery', 'arrived_at_destination') then
    v_new_status := 'in_progress';
  elsif p_granular_status = 'completed' then
    v_new_status := 'completed';
  elsif p_granular_status = 'failed' then
    v_new_status := 'cancelled';
  else
    raise exception 'Invalid granular status: %', p_granular_status;
  end if;

  update public.service_requests
  set status = v_new_status,
      granular_status = p_granular_status,
      completed_at = case when v_new_status = 'completed' then now() else completed_at end,
      cancellation_reason = case when p_granular_status = 'failed' then coalesce(p_notes, 'Failed / Unable to complete') else cancellation_reason end
  where id = p_request_id
  returning * into v_req;

  if p_lat is not null and p_lng is not null then
    update public.rider_profiles
    set current_lat = p_lat, current_lng = p_lng, location_updated_at = now()
    where id = auth.uid();
  end if;

  if v_new_status = 'completed' then
    v_rider_share := round(v_req.total_estimated_amount * 0.80, 2);

    update public.rider_assignments
    set status = 'completed', completed_at = now()
    where request_id = p_request_id and rider_id = auth.uid() and status = 'accepted';

    update public.schedules
    set status = 'completed'
    where request_id = p_request_id and rider_id = auth.uid();

    update public.rider_profiles
    set completed_deliveries = completed_deliveries + 1,
        total_earnings = total_earnings + v_rider_share,
        availability = 'available'
    where id = auth.uid();

    insert into public.payments (request_id, customer_id, rider_id, payment_type, amount, method, status, paid_at)
    values (
      p_request_id,
      v_req.customer_id,
      auth.uid(),
      'customer_charge',
      v_req.total_estimated_amount,
      v_req.payment_method,
      'paid',
      now()
    );
  elsif p_granular_status = 'failed' then
    update public.rider_profiles set availability = 'available' where id = auth.uid();
    update public.schedules set status = 'cancelled' where request_id = p_request_id and rider_id = auth.uid();
  end if;

  insert into public.task_updates (request_id, actor_id, previous_status, new_status, granular_status, notes, latitude, longitude)
  values (p_request_id, auth.uid(), v_prev_status, v_new_status, p_granular_status, p_notes, p_lat, p_lng);

  insert into public.notifications (user_id, target_role, title, body, type, request_id)
  values (
    v_req.customer_id,
    'customer',
    case when v_new_status = 'completed' then 'Delivery Completed' else 'Delivery Update' end,
    'Request ' || p_request_id || ' status updated to ' || replace(p_granular_status, '_', ' ') || '.',
    'task_update',
    p_request_id
  );

  return v_req;
end;
$$;

create or replace function public.cancel_service_request(
  p_request_id text,
  p_reason text
)
returns public.service_requests
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
  v_prev_status text;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if not (private.is_admin() or v_req.customer_id = auth.uid()) then
    raise exception 'Not authorized to cancel this request';
  end if;

  if not private.is_admin() and v_req.status not in ('pending', 'under_review', 'approved') then
    raise exception 'Request % can no longer be cancelled (status: %)', p_request_id, v_req.status;
  end if;

  v_prev_status := v_req.status;

  update public.service_requests
  set status = 'cancelled',
      granular_status = 'cancelled',
      cancellation_reason = coalesce(nullif(trim(p_reason), ''), 'Cancelled by user')
  where id = p_request_id
  returning * into v_req;

  update public.rider_assignments
  set status = 'cancelled'
  where request_id = p_request_id and status in ('assigned', 'accepted');

  insert into public.task_updates (request_id, actor_id, previous_status, new_status, granular_status, notes)
  values (p_request_id, auth.uid(), v_prev_status, 'cancelled', 'cancelled', p_reason);

  return v_req;
end;
$$;

create or replace function public.record_rider_payout(
  p_rider_id uuid,
  p_amount numeric,
  p_method text default 'GCash / Bank Transfer',
  p_reference text default null
)
returns public.rider_profiles
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_rider public.rider_profiles;
  v_pending numeric(12, 2);
begin
  if not private.is_admin() then
    raise exception 'Only administrators can record rider payouts';
  end if;

  if p_amount <= 0 then
    raise exception 'Payout amount must be positive';
  end if;

  select * into v_rider from public.rider_profiles where id = p_rider_id for update;
  if not found then
    raise exception 'Rider % not found', p_rider_id;
  end if;

  v_pending := greatest(0, v_rider.total_earnings - v_rider.paid_earnings);
  if p_amount > v_pending then
    raise exception 'Payout amount (%) exceeds pending earnings (%)', p_amount, v_pending;
  end if;

  update public.rider_profiles
  set paid_earnings = paid_earnings + p_amount
  where id = p_rider_id
  returning * into v_rider;

  insert into public.payments (rider_id, payment_type, amount, method, status, reference_no, processed_by, paid_at)
  values (p_rider_id, 'rider_payout', p_amount, p_method, 'paid', p_reference, auth.uid(), now());

  insert into public.notifications (user_id, target_role, title, body, type)
  values (p_rider_id, 'rider', 'Payout Recorded', 'A payout of PHP ' || p_amount::text || ' has been processed.', 'payout');

  insert into public.activity_logs (actor_id, actor_role, action, entity_type, entity_id, details)
  values (auth.uid(), 'admin', 'Recorded Rider Payout', 'rider_profile', p_rider_id::text, 'PHP ' || p_amount::text);

  return v_rider;
end;
$$;

create or replace function public.submit_review(
  p_request_id text,
  p_rating integer,
  p_comment text default '',
  p_reported_issue text default null
)
returns public.reviews
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_req public.service_requests;
  v_review public.reviews;
  v_avg numeric(3, 2);
begin
  if p_rating < 1 or p_rating > 5 then
    raise exception 'Rating must be between 1 and 5';
  end if;

  select * into v_req from public.service_requests where id = p_request_id for update;
  if not found then
    raise exception 'Service request % not found', p_request_id;
  end if;

  if v_req.customer_id <> auth.uid() then
    raise exception 'Only the requesting customer can review this request';
  end if;

  if v_req.status <> 'completed' then
    raise exception 'Only completed requests can be reviewed';
  end if;

  if v_req.has_review then
    raise exception 'This request has already been reviewed';
  end if;

  insert into public.reviews (request_id, customer_id, rider_id, rating, comment, reported_issue)
  values (p_request_id, auth.uid(), v_req.rider_id, p_rating, coalesce(p_comment, ''), nullif(trim(p_reported_issue), ''))
  returning * into v_review;

  update public.service_requests set has_review = true where id = p_request_id;

  if v_req.rider_id is not null then
    select round(avg(rating)::numeric, 2) into v_avg
    from public.reviews
    where rider_id = v_req.rider_id;

    update public.rider_profiles
    set rating = coalesce(v_avg, 5.00)
    where id = v_req.rider_id;
  end if;

  return v_review;
end;
$$;

-- ============================================================================
-- 6. SEED DEFAULT PRICING RULES & SYSTEM SETTINGS
-- ============================================================================

insert into public.pricing_rules (id, name, request_type, base_fee, distance_fee_per_km, size_surcharge, additional_charge, is_enabled, zone_name)
values
  ('srv_pkg', 'Package Delivery', 'local_delivery', 75, 12, 30, 0, true, 'Metro Manila Core'),
  ('srv_doc', 'Document Delivery', 'local_delivery', 65, 10, 15, 0, true, 'Metro Manila Core'),
  ('srv_err_groc', 'Grocery Shopping', 'errand_service', 95, 12, 0, 25, true, 'Metro Manila Core'),
  ('srv_err_med', 'Medicine Pickup', 'errand_service', 85, 10, 0, 25, true, 'Metro Manila Core')
on conflict (id) do nothing;

insert into public.system_settings (key, value)
values (
  'operational_config',
  '{"operating_hours":"7:00 AM - 9:00 PM Daily","service_areas":["Quezon City","Manila","Makati City","Pasig City","Mandaluyong City"],"booking_enabled":true}'::jsonb
)
on conflict (key) do nothing;

-- ============================================================================
-- 7. STORAGE BUCKETS & POLICIES
-- ============================================================================

insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('request-images', 'request-images', false),
  ('delivery-proofs', 'delivery-proofs', false)
on conflict (id) do nothing;

create policy "Avatars public read"
  on storage.objects for select to public
  using (bucket_id = 'avatars');

create policy "Users manage own avatar"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "Users update own avatar"
  on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "Users delete own avatar"
  on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "Request images authenticated upload"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'request-images' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "Request images authenticated read"
  on storage.objects for select to authenticated
  using (bucket_id = 'request-images');

create policy "Delivery proofs approved rider upload"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'delivery-proofs'
    and private.is_approved_rider()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Delivery proofs authenticated read"
  on storage.objects for select to authenticated
  using (bucket_id = 'delivery-proofs');

-- Enable Realtime on core operational tables
alter publication supabase_realtime add table public.service_requests;
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.rider_profiles;
alter publication supabase_realtime add table public.task_updates;
