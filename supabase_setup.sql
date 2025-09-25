-- Supabase Database Setup
-- Run this SQL in your Supabase SQL Editor

-- 1. Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    name TEXT,
    email TEXT,
    role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Create messages table
CREATE TABLE IF NOT EXISTS messages (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    sender_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    recipients TEXT[] DEFAULT '{}',
    priority TEXT DEFAULT 'normal' CHECK (priority IN ('normal', 'high', 'critical')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Create user_messages table (for tracking delivery)
CREATE TABLE IF NOT EXISTS user_messages (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    delivered_at TIMESTAMP WITH TIME ZONE,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Enable Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_messages ENABLE ROW LEVEL SECURITY;

-- 5. Create RLS policies for profiles
CREATE POLICY "Users can view their own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- 6. Create RLS policies for messages
CREATE POLICY "Users can view all messages" ON messages
    FOR SELECT USING (true);

CREATE POLICY "Authenticated users can insert messages" ON messages
    FOR INSERT WITH CHECK (auth.uid() = sender_id);

-- 7.1 Optional: Indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON messages(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_messages_user ON user_messages(user_id);

-- 8. Delivery channels and logging (email, sms, push)
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'delivery_channel') THEN
        CREATE TYPE delivery_channel AS ENUM ('email','sms','push');
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS deliveries (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    channel delivery_channel NOT NULL,
    status TEXT NOT NULL DEFAULT 'queued', -- queued | sent | delivered | failed
    provider TEXT,                         -- e.g., sendgrid | twilio | fcm
    error TEXT,
    queued_at TIMESTAMPTZ DEFAULT NOW(),
    sent_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ
);

ALTER TABLE deliveries ENABLE ROW LEVEL SECURITY;

-- Users can see their own delivery rows
CREATE POLICY "Users view own deliveries" ON deliveries
    FOR SELECT USING (auth.uid() = user_id);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_deliveries_message ON deliveries(message_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_user ON deliveries(user_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_channel ON deliveries(channel);

-- 9. Helper RPC to enqueue broadcast to all users (admin only)
CREATE OR REPLACE FUNCTION public.enqueue_broadcast_all(p_message_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    is_admin BOOLEAN;
BEGIN
    -- Ensure caller is admin
    SELECT (role = 'admin') INTO is_admin FROM public.profiles WHERE id = auth.uid();
    IF NOT COALESCE(is_admin, FALSE) THEN
        RAISE EXCEPTION 'Only admins can enqueue broadcasts';
    END IF;

    -- Create mapping rows for every profile
    INSERT INTO public.user_messages (message_id, user_id)
    SELECT p_message_id, p.id FROM public.profiles p
    ON CONFLICT DO NOTHING;

    -- Enqueue deliveries for all users, all channels
    INSERT INTO public.deliveries (message_id, user_id, channel, status)
    SELECT p_message_id, p.id, ch.channel, 'queued'
    FROM public.profiles p
    CROSS JOIN (VALUES ('email'::delivery_channel),('sms'),('push')) AS ch(channel)
    ON CONFLICT DO NOTHING;
END;$$;

REVOKE ALL ON FUNCTION public.enqueue_broadcast_all(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.enqueue_broadcast_all(UUID) TO authenticated;


-- 7. Create RLS policies for user_messages
CREATE POLICY "Users can view their own message deliveries" ON user_messages
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert message deliveries" ON user_messages
    FOR INSERT WITH CHECK (true);

-- 8. Create function to handle new user registration
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, name, email, role)
    VALUES (NEW.id, NEW.raw_user_meta_data->>'name', NEW.email, 'user');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 9. Create trigger for new user registration
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 10. Insert a test admin user (replace with your actual email)
-- You'll need to register this user through Supabase Auth first
-- Then update the role to 'admin' manually
