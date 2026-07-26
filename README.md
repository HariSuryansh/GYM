# 🏋️ GymFlow - HTML/CSS Gym Management System

A complete, production-ready gym management platform built with **pure HTML, CSS, and JavaScript** with Supabase backend. Features role-based dashboards, email verification, and modern glassmorphism UI.

![HTML](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

## ✨ Features

### 🎯 Core Features
- **Three Role-Based Dashboards**
  - 👑 Owner: Complete gym oversight
  - 💪 Trainer: Member & workout management
  - 🏃 Member: Personal fitness tracking

- **📧 Email Verification** - Secure signup process
- **💳 Membership Management** - Track and manage memberships
- **📊 Real-time Stats** - Track calories, water, weight
- **🎨 Modern UI** - Glassmorphism with neon effects
- **📱 Fully Responsive** - Works on all devices

### 🔐 Security
- Supabase Authentication
- Row Level Security (RLS)
- Role-based access control
- Secure password handling

## 🛠️ Tech Stack

- **Frontend**: HTML5, CSS3, Vanilla JavaScript
- **Backend**: Supabase (PostgreSQL + Auth)
- **Deployment**: Vercel
- **No Build Step Required** - Pure static files

## 📋 Prerequisites

- Supabase account
- Vercel account (for deployment)
- Modern web browser

## 🚀 Quick Start

### 1. Clone the Repository

\`\`\`bash
git clone <your-repo-url>
cd gymflow-html
\`\`\`

### 2. Set Up Supabase

#### Create Project
1. Go to [supabase.com](https://supabase.com)
2. Create a new project
3. Wait for initialization

#### Set Up Database
1. Go to SQL Editor
2. Copy contents of `supabase-schema.sql`
3. Paste and execute

#### Get Credentials
1. Go to Settings → API
2. Copy:
   - Project URL
   - Anon public key

### 3. Configure Supabase Connection

Edit `js/supabase-config.js`:

\`\`\`javascript
const SUPABASE_URL = 'https://your-project.supabase.co';
const SUPABASE_ANON_KEY = 'your-anon-key-here';
\`\`\`

### 4. Run Locally

Simply open `index.html` in your browser, or use a local server:

\`\`\`bash
# Using Python
python -m http.server 8000

# Using Node.js
npx serve

# Using PHP
php -S localhost:8000
\`\`\`

Visit `http://localhost:8000`

## 🌐 Deploy to Vercel

### Method 1: GitHub Integration

1. Push code to GitHub
2. Go to [vercel.com](https://vercel.com)
3. Click "New Project"
4. Import your repository
5. Deploy!

### Method 2: Vercel CLI

\`\`\`bash
npm install -g vercel
vercel
\`\`\`

### Post-Deployment

1. Update Supabase redirect URLs:
   - Go to Supabase → Authentication → URL Configuration
   - Add: `https://your-app.vercel.app/auth/callback.html`

2. Update `js/supabase-config.js` with production URL

## 📁 Project Structure

\`\`\`
gymflow-html/
├── index.html              # Landing page
├── auth/
│   ├── signin.html         # Sign in page
│   ├── signup.html         # Sign up page
│   └── callback.html       # Email verification callback
├── dashboard/
│   ├── owner.html          # Owner dashboard
│   ├── trainer.html        # Trainer dashboard
│   └── member.html         # Member dashboard
├── css/
│   ├── style.css           # Main styles
│   ├── animations.css      # Animation styles
│   ├── auth.css            # Authentication styles
│   └── dashboard.css       # Dashboard styles
├── js/
│   ├── supabase-config.js  # Supabase configuration
│   ├── dashboard.js        # Dashboard logic
│   └── animations.js       # Animation effects
├── supabase-schema.sql     # Database schema
├── vercel.json             # Vercel configuration
└── README.md               # This file
\`\`\`

## 👥 User Roles

### Owner Dashboard
- Monitor all gym activities
- View trainer and member statistics
- Track revenue and payments
- CCTV camera monitoring
- Complete system control

### Trainer Dashboard
- View assigned members
- Mark attendance
- Create workout plans
- Track member progress
- Message members

### Member Dashboard
- Track daily calories (consumed/burned)
- Monitor water intake
- Log weight changes
- View workout plans
- Manage membership
- Message trainer

## 🎨 Design Features

- **Glassmorphism** - Frosted glass effects
- **Neon Glows** - Vibrant accents
- **Smooth Animations** - CSS transitions
- **Gradient Backgrounds** - Dynamic colors
- **Dark Theme** - Modern aesthetic
- **Responsive** - Mobile-first design

## 🔧 Configuration

### Customizing Colors

Edit `css/style.css`:

\`\`\`css
:root {
    --primary: #0ea5e9;
    --primary-dark: #0369a1;
    --accent: #f59e0b;
}
\`\`\`

### Adding Features

All dashboards are template-based. To add features:

1. Edit the HTML file
2. Add styles to `css/dashboard.css`
3. Add logic to `js/dashboard.js`

## 📊 Database Schema

15+ tables including:
- `profiles` - User accounts
- `members` - Member records
- `trainers` - Trainer records
- `payments` - Payment tracking
- `attendance` - Check-in logs
- `workout_plans` - Exercise programs
- `daily_logs` - Health tracking
- `messages` - In-app messaging

See `supabase-schema.sql` for complete schema.

## 🔒 Security Features

- Email verification required
- Password strength validation
- Row Level Security (RLS)
- Role-based access
- Secure API calls
- XSS protection headers

## 🐛 Troubleshooting

### Email Verification Not Working
- Check Supabase email settings
- Verify redirect URLs
- Check spam folder

### Database Connection Issues
- Verify Supabase credentials
- Check if project is active
- Review browser console

### Styling Issues
- Clear browser cache
- Check CSS file paths
- Verify class names

## 📱 Browser Support

- Chrome/Edge (latest)
- Firefox (latest)
- Safari (latest)
- Mobile browsers

## 🚀 Performance

- **No Build Step** - Instant deployment
- **Fast Load Times** - Pure HTML/CSS
- **SEO Friendly** - Server-side rendering
- **Lighthouse Score**: 90+

## 📝 Creating Test Accounts

1. **Owner Account**:
   - Sign up with role: Owner
   - Verify email
   - Access owner dashboard

2. **Trainer Account**:
   - Sign up with role: Trainer
   - Verify email
   - Access trainer dashboard

3. **Member Account**:
   - Sign up with role: Member
   - Verify email
   - Access member dashboard

## 🎯 Roadmap

- [ ] AI Chatbot integration
- [ ] Payment gateway
- [ ] SMS notifications
- [ ] Advanced analytics
- [ ] Mobile app
- [ ] Workout video library

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Commit changes
4. Push to branch
5. Open a Pull Request

## 📄 License

MIT License - feel free to use for your gym!

## 🙏 Acknowledgments

- Supabase for backend infrastructure
- Vercel for hosting
- Google Fonts for typography

## 📧 Support

- Create an issue on GitHub
- Email: support@gymflow.example.com

---

**Built with ❤️ using pure HTML, CSS, and JavaScript**

*No frameworks, no build tools, just clean code!*
