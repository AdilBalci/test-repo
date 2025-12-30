-- STORM Commander & Motors Database Schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- STORM Commander Core Tables
-- ==========================================

-- Tasks Table
CREATE TABLE IF NOT EXISTS tasks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  motor_id VARCHAR(255) NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  assigned_to VARCHAR(50) CHECK (assigned_to IN ('claude', 'jules', 'windsurf')),
  status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'stuck', 'cancelled')),
  priority VARCHAR(50) DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'critical')),
  progress_percent INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE,
  error_log TEXT[],
  questions JSONB[],
  output JSONB
);

-- Questions Table
CREATE TABLE IF NOT EXISTS questions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  task_id UUID REFERENCES tasks(id),
  from_ai VARCHAR(50),
  question TEXT NOT NULL,
  question_type VARCHAR(50) CHECK (question_type IN ('info', 'decision', 'technical', 'critical')),
  status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'answered', 'escalated')),
  answer TEXT,
  answered_by VARCHAR(50) CHECK (answered_by IN ('commander', 'adil')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  answered_at TIMESTAMP WITH TIME ZONE
);

-- Logs Table
CREATE TABLE IF NOT EXISTS logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  task_id UUID REFERENCES tasks(id),
  ai VARCHAR(50),
  action VARCHAR(255),
  details JSONB,
  timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Decisions Table
CREATE TABLE IF NOT EXISTS decisions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  topic VARCHAR(255),
  decision TEXT,
  made_by VARCHAR(50) CHECK (made_by IN ('commander', 'adil')),
  context TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ==========================================
-- Motor 3: Social Poster Tables
-- ==========================================

-- Accounts Table
CREATE TABLE IF NOT EXISTS accounts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  platform VARCHAR(50) NOT NULL,
  account_name VARCHAR(255) NOT NULL,
  account_type VARCHAR(50),
  credentials JSONB, -- Encrypted
  settings JSONB,
  status VARCHAR(50),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Posts Table
CREATE TABLE IF NOT EXISTS posts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  content_id UUID, -- References Content Engine ID
  platform VARCHAR(50) NOT NULL,
  account_id UUID REFERENCES accounts(id),
  content JSONB NOT NULL,
  status VARCHAR(50) DEFAULT 'queued' CHECK (status IN ('queued', 'published', 'failed', 'cancelled')),
  scheduled_at TIMESTAMP WITH TIME ZONE,
  published_at TIMESTAMP WITH TIME ZONE,
  platform_post_id VARCHAR(255),
  platform_post_url TEXT,
  error_message TEXT,
  retry_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Queue Jobs Table (for Bull/Redis tracking)
CREATE TABLE IF NOT EXISTS queue_jobs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  post_id UUID REFERENCES posts(id),
  job_id VARCHAR(255),
  status VARCHAR(50),
  attempts INTEGER DEFAULT 0,
  last_error TEXT,
  next_attempt_at TIMESTAMP WITH TIME ZONE
);

-- ==========================================
-- Motor 7: Analytics Engine Tables
-- ==========================================

-- Metrics Raw
CREATE TABLE IF NOT EXISTS metrics_raw (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  platform VARCHAR(50),
  metric_name VARCHAR(255),
  metric_value NUMERIC,
  dimensions JSONB,
  collected_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Metrics Daily
CREATE TABLE IF NOT EXISTS metrics_daily (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  date DATE NOT NULL,
  platform VARCHAR(50),
  metric_name VARCHAR(255),
  value NUMERIC,
  previous_value NUMERIC,
  change_percent NUMERIC
);

-- Followers History
CREATE TABLE IF NOT EXISTS followers_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  platform VARCHAR(50),
  account_id VARCHAR(255),
  follower_count INTEGER,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Posts Performance
CREATE TABLE IF NOT EXISTS posts_performance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  post_id VARCHAR(255), -- Link to Social Poster posts table? using varchar for flexibility
  platform VARCHAR(50),
  impressions INTEGER DEFAULT 0,
  likes INTEGER DEFAULT 0,
  comments INTEGER DEFAULT 0,
  shares INTEGER DEFAULT 0,
  saves INTEGER DEFAULT 0,
  clicks INTEGER DEFAULT 0,
  engagement_rate NUMERIC,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Revenue Daily
CREATE TABLE IF NOT EXISTS revenue_daily (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  date DATE NOT NULL,
  product VARCHAR(255),
  country VARCHAR(50),
  currency VARCHAR(10),
  amount_local NUMERIC,
  amount_usd NUMERIC,
  new_customers INTEGER,
  churned_customers INTEGER
);

-- Goals
CREATE TABLE IF NOT EXISTS goals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  metric VARCHAR(255),
  target_value NUMERIC,
  current_value NUMERIC,
  period VARCHAR(50) CHECK (period IN ('daily', 'weekly', 'monthly')),
  start_date DATE,
  end_date DATE,
  status VARCHAR(50) CHECK (status IN ('on_track', 'at_risk', 'achieved', 'missed'))
);

-- Alerts Log
CREATE TABLE IF NOT EXISTS alerts_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  alert_type VARCHAR(50),
  message TEXT,
  data JSONB,
  delivered_via TEXT[],
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Reports
CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  report_type VARCHAR(50),
  period_start DATE,
  period_end DATE,
  data JSONB,
  file_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
