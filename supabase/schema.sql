-- ==============================================================================
-- SIKKA (سِكّة) — SUPABASE DATABASE SCHEMA
-- Project ID: lnzmrhummzfehuijkbuw
-- Run this complete script in Supabase Dashboard > SQL Editor:
-- https://supabase.com/dashboard/project/lnzmrhummzfehuijkbuw/sql
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==============================================================================
-- 2. PROFILES TABLE (المستخدمين - ركاب وكباتن)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    phone TEXT UNIQUE,
    email TEXT,
    role TEXT NOT NULL DEFAULT 'passenger' CHECK (role IN ('passenger', 'captain')),
    avatar_url TEXT,
    rating NUMERIC(3, 2) DEFAULT 5.0,
    total_rides INT DEFAULT 0,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'inactive')),
    is_captain_verified BOOLEAN NOT NULL DEFAULT false,
    captain_status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS is_captain_verified BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS captain_status TEXT NOT NULL DEFAULT 'pending';

-- RLS for profiles
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public profiles are readable by authenticated users" ON public.profiles;
CREATE POLICY "Public profiles are readable by authenticated users"
    ON public.profiles FOR SELECT
    TO authenticated
    USING (true);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
CREATE POLICY "Users can insert their own profile"
    ON public.profiles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

-- Trigger to create profile automatically on auth.users signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, phone, email, role, is_captain_verified, captain_status)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', 'مستخدم سِكّة'),
        NULLIF(COALESCE(NULLIF(NEW.phone, ''), NEW.raw_user_meta_data->>'phone'), ''),
        NULLIF(COALESCE(NEW.raw_user_meta_data->>'contact_email', NEW.email), ''),
        COALESCE(NEW.raw_user_meta_data->>'role', 'passenger'),
        false,
        'pending'
    )
    ON CONFLICT (id) DO UPDATE SET
        full_name = EXCLUDED.full_name,
        phone = COALESCE(EXCLUDED.phone, public.profiles.phone),
        email = COALESCE(EXCLUDED.email, public.profiles.email),
        role = EXCLUDED.role;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- 3. CAPTAIN VEHICLES & APPLICATIONS (بيانات سيارات الكباتن والتوثيق)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.captain_vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    captain_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    vehicle_model TEXT NOT NULL,
    license_plate TEXT NOT NULL,
    vehicle_color TEXT,
    seats_capacity INT NOT NULL DEFAULT 4,
    has_ac BOOLEAN DEFAULT true,
    smoking_allowed BOOLEAN DEFAULT false,
    national_id_front TEXT,
    national_id_back TEXT,
    driver_license_front TEXT,
    driver_license_back TEXT,
    vehicle_license_front TEXT,
    vehicle_license_back TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'more_info')),
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_captain_vehicles_captain_id ON public.captain_vehicles(captain_id);

ALTER TABLE public.captain_vehicles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Captains can view their own vehicle details" ON public.captain_vehicles;
CREATE POLICY "Captains can view their own vehicle details"
    ON public.captain_vehicles FOR SELECT
    TO authenticated
    USING (true);

DROP POLICY IF EXISTS "Captains can insert their own vehicle details" ON public.captain_vehicles;
CREATE POLICY "Captains can insert their own vehicle details"
    ON public.captain_vehicles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = captain_id);

DROP POLICY IF EXISTS "Captains can update their own vehicle details" ON public.captain_vehicles;
CREATE POLICY "Captains can update their own vehicle details"
    ON public.captain_vehicles FOR UPDATE
    TO authenticated
    USING (auth.uid() = captain_id);

-- ==============================================================================
-- 4. RIDES TABLE (الرحلات المنشورة للكباتن)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.rides (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    captain_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    pickup_title TEXT NOT NULL,
    pickup_lat DOUBLE PRECISION NOT NULL,
    pickup_lng DOUBLE PRECISION NOT NULL,
    dropoff_title TEXT NOT NULL,
    dropoff_lat DOUBLE PRECISION NOT NULL,
    dropoff_lng DOUBLE PRECISION NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    is_scheduled BOOLEAN DEFAULT true,
    total_seats INT NOT NULL DEFAULT 3,
    available_seats INT NOT NULL DEFAULT 3,
    seat_price NUMERIC(10, 2) NOT NULL,
    accept_cash BOOLEAN DEFAULT true,
    accept_wallet BOOLEAN DEFAULT true,
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'ongoing', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.rides ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view scheduled and ongoing rides" ON public.rides;
CREATE POLICY "Anyone can view scheduled and ongoing rides"
    ON public.rides FOR SELECT
    TO authenticated
    USING (status IN ('scheduled', 'ongoing') OR auth.uid() = captain_id);

DROP POLICY IF EXISTS "Captains can insert rides" ON public.rides;
CREATE POLICY "Captains can insert rides"
    ON public.rides FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = captain_id);

DROP POLICY IF EXISTS "Captains can update their own rides" ON public.rides;
CREATE POLICY "Captains can update their own rides"
    ON public.rides FOR UPDATE
    TO authenticated
    USING (auth.uid() = captain_id);

-- ==============================================================================
-- 5. RIDE REQUESTS & BOOKINGS (طلبات الركوب والحجوزات ومؤقت الـ 10 ثواني)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.ride_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ride_id UUID NOT NULL REFERENCES public.rides(id) ON DELETE CASCADE,
    passenger_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    seats_count INT NOT NULL DEFAULT 1,
    total_fare NUMERIC(10, 2) NOT NULL,
    payment_method TEXT NOT NULL DEFAULT 'cash' CHECK (payment_method IN ('cash', 'wallet')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'expired', 'cancelled')),
    expires_at TIMESTAMPTZ DEFAULT (TIMEZONE('utc'::text, NOW()) + INTERVAL '10 seconds'),
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.ride_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Passengers can view their own requests" ON public.ride_requests;
CREATE POLICY "Passengers can view their own requests"
    ON public.ride_requests FOR SELECT
    TO authenticated
    USING (auth.uid() = passenger_id);

DROP POLICY IF EXISTS "Captains can view requests for their rides" ON public.ride_requests;
CREATE POLICY "Captains can view requests for their rides"
    ON public.ride_requests FOR SELECT
    TO authenticated
    USING (EXISTS (
        SELECT 1 FROM public.rides WHERE id = ride_requests.ride_id AND captain_id = auth.uid()
    ));

DROP POLICY IF EXISTS "Passengers can create ride requests" ON public.ride_requests;
CREATE POLICY "Passengers can create ride requests"
    ON public.ride_requests FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = passenger_id);

DROP POLICY IF EXISTS "Captains and Passengers can update their requests" ON public.ride_requests;
CREATE POLICY "Captains and Passengers can update their requests"
    ON public.ride_requests FOR UPDATE
    TO authenticated
    USING (
        auth.uid() = passenger_id OR
        EXISTS (
            SELECT 1 FROM public.rides WHERE id = ride_requests.ride_id AND captain_id = auth.uid()
        )
    );

CREATE OR REPLACE FUNCTION public.decrement_available_seats(
    p_ride_id UUID,
    p_count INT
)
RETURNS VOID AS $$
BEGIN
    UPDATE public.rides
    SET available_seats = GREATEST(0, available_seats - p_count),
        updated_at = TIMEZONE('utc'::text, NOW())
    WHERE id = p_ride_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- 6. CAPTAIN BALANCES & COMMISSIONS (محفظة الكابتن وعمولة سِكّة الـ 10%)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.captain_balances (
    captain_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
    outstanding_due NUMERIC(10, 2) NOT NULL DEFAULT 0.0,
    credit_limit NUMERIC(10, 2) NOT NULL DEFAULT 500.0,
    total_earned NUMERIC(10, 2) NOT NULL DEFAULT 0.0,
    is_suspended BOOLEAN DEFAULT false,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.captain_balances ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Captains can view their own balance" ON public.captain_balances;
CREATE POLICY "Captains can view their own balance"
    ON public.captain_balances FOR SELECT
    TO authenticated
    USING (auth.uid() = captain_id);

DROP POLICY IF EXISTS "Captains can insert their own balance" ON public.captain_balances;
CREATE POLICY "Captains can insert their own balance"
    ON public.captain_balances FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = captain_id);

DROP POLICY IF EXISTS "Captains can update their own balance" ON public.captain_balances;
CREATE POLICY "Captains can update their own balance"
    ON public.captain_balances FOR UPDATE
    TO authenticated
    USING (auth.uid() = captain_id);

CREATE OR REPLACE FUNCTION public.record_captain_ride_commission(
    p_captain_id UUID,
    p_fee NUMERIC,
    p_earned NUMERIC
)
RETURNS VOID AS $$
BEGIN
    INSERT INTO public.captain_balances (captain_id, outstanding_due, total_earned)
    VALUES (p_captain_id, p_fee, p_earned)
    ON CONFLICT (captain_id) DO UPDATE SET
        outstanding_due = public.captain_balances.outstanding_due + EXCLUDED.outstanding_due,
        total_earned = public.captain_balances.total_earned + EXCLUDED.total_earned,
        updated_at = TIMEZONE('utc'::text, NOW());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- 7. TRANSACTIONS & SETTLEMENTS (المعاملات المالية وسداد إنستاباي)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ride_id UUID REFERENCES public.rides(id) ON DELETE SET NULL,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    amount NUMERIC(10, 2) NOT NULL,
    platform_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.0,
    net_amount NUMERIC(10, 2) NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('ride_collection', 'platform_commission', 'settlement', 'wallet_topup')),
    status TEXT NOT NULL DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'failed')),
    reference_number TEXT,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own transactions" ON public.transactions;
CREATE POLICY "Users can view their own transactions"
    ON public.transactions FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own transactions" ON public.transactions;
CREATE POLICY "Users can insert their own transactions"
    ON public.transactions FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- ==============================================================================
-- 8. REALTIME REPLICATION (تفعيل التزامن الفوري للرحلات والطلبات)
-- ==============================================================================
DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.rides;
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.ride_requests;
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- ==============================================================================
-- 9. INDEXES FOR HIGH PERFORMANCE (فهارس السرعة والبحث)
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_rides_status ON public.rides(status);
CREATE INDEX IF NOT EXISTS idx_rides_departure ON public.rides(departure_time);
CREATE INDEX IF NOT EXISTS idx_rides_pickup_dropoff ON public.rides(pickup_title, dropoff_title);
CREATE INDEX IF NOT EXISTS idx_ride_requests_ride_id ON public.ride_requests(ride_id);
CREATE INDEX IF NOT EXISTS idx_ride_requests_status ON public.ride_requests(status);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);

-- ==============================================================================
-- 10. NOTIFICATIONS TABLE (الإشعارات المباشرة للمستخدمين)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'system',
    route_info TEXT,
    action_route TEXT,
    action_text TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own notifications" ON public.notifications;
CREATE POLICY "Users can view their own notifications"
    ON public.notifications FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own notifications" ON public.notifications;
CREATE POLICY "Users can insert their own notifications"
    ON public.notifications FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own notifications" ON public.notifications;
CREATE POLICY "Users can update their own notifications"
    ON public.notifications FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own notifications" ON public.notifications;
CREATE POLICY "Users can delete their own notifications"
    ON public.notifications FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- ==============================================================================
-- 11. RATINGS TABLE (تقييمات الرحلات والكباتن)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.ratings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ride_id UUID REFERENCES public.rides(id) ON DELETE CASCADE,
    reviewer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reviewee_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    score NUMERIC(2, 1) NOT NULL CHECK (score >= 1.0 AND score <= 5.0),
    feedback TEXT,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

ALTER TABLE public.ratings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can read ratings" ON public.ratings;
CREATE POLICY "Users can read ratings"
    ON public.ratings FOR SELECT
    TO authenticated
    USING (true);

DROP POLICY IF EXISTS "Users can submit their own ratings" ON public.ratings;
CREATE POLICY "Users can submit their own ratings"
    ON public.ratings FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = reviewer_id);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_ratings_reviewee_id ON public.ratings(reviewee_id);
