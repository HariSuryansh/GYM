# 🚀 GymFlow HTML - Deployment Guide

Complete guide to deploy your gym management system to production.

## Prerequisites ✅

- [ ] Supabase account
- [ ] Vercel account
- [ ] GitHub account (optional)
- [ ] Project files downloaded

## Part 1: Supabase Setup (5 minutes)

### 1.1 Create Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Click **"New Project"**
3. Fill in details:
   - **Name**: `gymflow-production`
   - **Database Password**: Create a strong password (save it!)
   - **Region**: Choose closest to your users
4. Click **"Create new project"**
5. Wait 2-3 minutes for setup

### 1.2 Set Up Database

1. Click **"SQL Editor"** in left sidebar
2. Click **"New query"**
3. Open `supabase-schema.sql` from your project folder
4. Copy **ALL** contents (Ctrl+A, Ctrl+C)
5. Paste into SQL Editor
6. Click **"Run"** (or press Ctrl+Enter)
7. Wait for success message
8. Go to **"Table Editor"** to verify tables created

### 1.3 Configure Email Authentication

1. Go to **Authentication** → **Providers**
2. Make sure **Email** is enabled
3. Go to **Authentication** → **URL Configuration**
4. Set **Site URL**: `http://localhost:8000` (for now)
5. Add **Redirect URLs**:
   ```
   http://localhost:8000/auth/callback.html
   http://localhost:8000/**
   ```

### 1.4 Get Your Credentials

1. Go to **Settings** → **API**
2. Copy and save these values:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public**: `eyJhbG...` (the long key)
   - **service_role**: `eyJhbG...` (keep this SECRET!)

## Part 2: Configure Your App (2 minutes)

### 2.1 Update Supabase Configuration

1. Open `js/supabase-config.js` in a text editor
2. Find these lines:
   ```javascript
   const SUPABASE_URL = 'https://your-project.supabase.co';
   const SUPABASE_ANON_KEY = 'your-anon-key-here';
   ```
3. Replace with YOUR credentials:
   ```javascript
   const SUPABASE_URL = 'https://abcdefgh.supabase.co';  // Your URL
   const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';  // Your anon key
   ```
4. Save the file

## Part 3: Test Locally (3 minutes)

### 3.1 Run Local Server

Choose one method:

**Python:**
```bash
python -m http.server 8000
```

**Node.js:**
```bash
npx serve -p 8000
```

**PHP:**
```bash
php -S localhost:8000
```

### 3.2 Test the Application

1. Open browser to `http://localhost:8000`
2. Click **"Get Started Free"**
3. Create a test account:
   - Email: test@example.com
   - Password: testpass123
   - Role: Member
4. Check your email for verification
5. Click verification link
6. Sign in

If everything works → Proceed to deployment!

## Part 4: Deploy to Vercel (5 minutes)

### Method A: GitHub + Vercel (Recommended)

#### Step 1: Push to GitHub

```bash
# Initialize git (if not done)
git init

# Add all files
git add .

# Commit
git commit -m "Initial commit: GymFlow HTML"

# Create repository on GitHub.com, then:
git remote add origin https://github.com/YOUR_USERNAME/gymflow-html.git
git push -u origin main
```

#### Step 2: Deploy with Vercel

1. Go to [vercel.com](https://vercel.com)
2. Sign up/Login (use GitHub account)
3. Click **"Add New..."** → **"Project"**
4. Import your GitHub repository
5. Configure:
   - **Framework Preset**: Other
   - **Root Directory**: `./`
   - **Build Command**: (leave empty)
   - **Output Directory**: (leave empty)
6. Click **"Deploy"**
7. Wait 1-2 minutes
8. Your app is live! 🎉

### Method B: Vercel CLI

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
cd gymflow-html
vercel

# Follow prompts
# - Set up and deploy? Yes
# - Which scope? Your account
# - Link to existing project? No
# - Project name? gymflow-html
# - Directory? ./
# - Override settings? No

# Deploy to production
vercel --prod
```

## Part 5: Post-Deployment (3 minutes)

### 5.1 Get Your Live URL

After deployment, Vercel gives you a URL like:
```
https://gymflow-html.vercel.app
```

### 5.2 Update Supabase Redirect URLs

1. Go back to Supabase
2. Go to **Authentication** → **URL Configuration**
3. Update **Site URL**: `https://gymflow-html.vercel.app`
4. Update **Redirect URLs**:
   ```
   https://gymflow-html.vercel.app/auth/callback.html
   https://gymflow-html.vercel.app/**
   http://localhost:8000/auth/callback.html
   http://localhost:8000/**
   ```
5. Save changes

### 5.3 Test Production Deployment

1. Visit your Vercel URL
2. Sign up with a NEW email
3. Verify email works
4. Sign in
5. Test dashboard features

## Part 6: Custom Domain (Optional)

### 6.1 Add Domain in Vercel

1. Go to your project in Vercel
2. Click **"Settings"** → **"Domains"**
3. Add your domain (e.g., `gymflow.com`)
4. Follow DNS configuration instructions

### 6.2 Update Supabase

1. Add custom domain to Supabase redirect URLs
2. Update Site URL to your custom domain

## 🎯 Production Checklist

- [ ] Supabase project created
- [ ] Database schema executed
- [ ] Email authentication configured
- [ ] Supabase credentials added to code
- [ ] Local testing successful
- [ ] Code pushed to GitHub
- [ ] Vercel deployment successful
- [ ] Supabase redirect URLs updated
- [ ] Email verification tested
- [ ] All three dashboards accessible
- [ ] Mobile responsive verified

## 🔒 Security Checklist

- [ ] Never commit `service_role` key to GitHub
- [ ] Only use `anon` key in frontend
- [ ] RLS policies enabled in Supabase
- [ ] Email verification required
- [ ] HTTPS enforced (automatic with Vercel)

## 📊 Add Sample Data (Optional)

Go to Supabase SQL Editor and run:

```sql
-- Add sample CCTV cameras
INSERT INTO cctv_logs (camera_id, camera_name, location, status)
VALUES 
  ('CAM001', 'Main Entrance', 'Front Door', 'online'),
  ('CAM002', 'Gym Floor', 'Workout Area', 'online'),
  ('CAM003', 'Cardio Zone', 'Cardio Section', 'online'),
  ('CAM004', 'Locker Room', 'Changing Area', 'offline');

-- Add sample exercises
INSERT INTO exercises (name, description, category, difficulty_level, calories_per_hour)
VALUES 
  ('Treadmill Running', 'Cardio exercise', 'cardio', 'beginner', 600),
  ('Bench Press', 'Chest exercise', 'strength', 'intermediate', 300),
  ('Squats', 'Leg exercise', 'strength', 'intermediate', 350),
  ('Yoga', 'Flexibility', 'flexibility', 'beginner', 200);
```

## 🐛 Troubleshooting

### Deployment Failed
- Check all files are committed
- Verify `vercel.json` is valid JSON
- Check Vercel build logs

### Email Verification Not Working
- Verify redirect URLs in Supabase
- Check email provider settings
- Look in spam folder

### Database Errors
- Verify schema was executed
- Check RLS policies are enabled
- Review Supabase logs

### Styling Issues
- Clear browser cache (Ctrl+Shift+R)
- Check CSS file paths
- Verify files deployed correctly

## 📈 Monitoring

### Vercel Analytics
1. Go to project in Vercel
2. Click **"Analytics"** tab
3. Enable Web Analytics

### Supabase Monitoring
1. Go to Supabase dashboard
2. Check **Database** → **Database** for usage
3. Monitor **Auth** → **Users** for signups

## 🔄 Updating Your Site

After making changes:

```bash
git add .
git commit -m "Update description"
git push

# Vercel auto-deploys on push!
```

## 💰 Cost Estimate

### Free Tier (Perfect for Testing)
- **Vercel**: Free (Hobby plan)
- **Supabase**: Free (500MB DB, 50K MAU)
- **Total**: $0/month

### Production (100 members)
- **Vercel**: $20/month (Pro plan)
- **Supabase**: $25/month (Pro plan)
- **Total**: $45/month

### Production (1000+ members)
- **Vercel**: $20/month
- **Supabase**: $599/month (Team plan)
- **Total**: $619/month

## 🎉 Congratulations!

Your GymFlow system is now live! 

### Next Steps:
1. Create accounts for all roles (owner, trainer, member)
2. Customize colors and branding
3. Add your gym's logo
4. Share with your team!

## 📞 Support

Need help?
- Review `README.md` for detailed docs
- Check `QUICKSTART.md` for basics
- Create an issue on GitHub
- Email: support@gymflow.example.com

---

**Your gym management system is production-ready!** 🏋️‍♂️💪
