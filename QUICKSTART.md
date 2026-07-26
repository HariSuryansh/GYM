# ⚡ GymFlow HTML - Quick Start Guide

Get your gym management system running in 5 minutes!

## Step 1: Get the Code ✅

Download and extract the project files to your computer.

## Step 2: Set Up Supabase (3 minutes) 🗄️

### Create Project
1. Go to [supabase.com](https://supabase.com)
2. Sign up/Login
3. Click "New Project"
4. Name it "gymflow-production"
5. Create project

### Set Up Database
1. Go to **SQL Editor** in Supabase
2. Open `supabase-schema.sql` from project folder
3. Copy ALL contents
4. Paste in SQL Editor
5. Click **"Run"**
6. Wait for success message

### Get Your Keys
1. Go to **Settings** → **API**
2. Copy these values:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: `eyJhbG...`

## Step 3: Configure Your App (1 minute) ⚙️

1. Open `js/supabase-config.js` in a text editor
2. Replace these lines:

\`\`\`javascript
const SUPABASE_URL = 'https://your-project.supabase.co';  // ← Put your URL here
const SUPABASE_ANON_KEY = 'your-anon-key-here';           // ← Put your key here
\`\`\`

3. Save the file

## Step 4: Run the App (1 minute) 🚀

### Option A: Simple (Double-click)
Just open `index.html` in your web browser!

### Option B: With Local Server (Recommended)

**Using Python:**
\`\`\`bash
python -m http.server 8000
\`\`\`

**Using Node.js:**
\`\`\`bash
npx serve
\`\`\`

**Using PHP:**
\`\`\`bash
php -S localhost:8000
\`\`\`

Then visit: `http://localhost:8000`

## Step 5: Create Your First Account 👤

1. Click **"Get Started Free"**
2. Fill in the form:
   - Name: Your Name
   - Email: your@email.com
   - Phone: (optional)
   - Role: **Member** (try this first)
   - Password: (at least 8 characters)

3. Click **"Create Account"**
4. Check your email for verification link
5. Click the verification link
6. Go back and click **"Sign In"**

## 🎉 You're Done!

You should now see the Member Dashboard with:
- Membership card
- Today's stats (calories, water, weight)
- Quick actions

## 🧪 Try Different Roles

Create multiple accounts with different roles to see all features:

- **Owner**: Full system access
- **Trainer**: Member management
- **Member**: Personal tracking

## 🌐 Deploy to Vercel (Optional)

Want to make it live on the internet?

1. Create account on [vercel.com](https://vercel.com)
2. Push code to GitHub
3. Import repository in Vercel
4. Deploy!
5. Update Supabase redirect URLs with your new URL

## ⚠️ Common Issues

### "Email not verified"
- Check your email (including spam)
- Click the verification link
- Try signing in again

### "Database connection failed"
- Check your Supabase credentials
- Make sure you ran the SQL schema
- Verify project is active

### Can't see dashboard
- Make sure you're signed in
- Check browser console (F12) for errors
- Clear browser cache

## 🎨 Customize

Want to change colors? Edit `css/style.css`:

\`\`\`css
:root {
    --primary: #0ea5e9;    /* Change to your color */
    --accent: #f59e0b;     /* Change to your color */
}
\`\`\`

## 📚 What's Next?

- Read `README.md` for full documentation
- Explore all three dashboards
- Customize the design
- Deploy to production

## 🆘 Need Help?

- Check `README.md` for detailed docs
- Open an issue on GitHub
- Email: support@gymflow.example.com

---

**Enjoy your new gym management system!** 💪🎉
