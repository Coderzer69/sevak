# Disaster Management System

A comprehensive web-based disaster management platform built with HTML, CSS, JavaScript, Supabase, and Firebase.

## 🚀 Features

### User Management
- **User Registration & Authentication** - Secure user signup and login
- **Role-based Access Control** - Admin, User, and Student roles
- **Profile Management** - User profile setup and management

### Emergency Management
- **Emergency Dashboard** - Real-time emergency monitoring
- **Broadcast System** - Multi-channel emergency notifications (Email, SMS, Push)
- **Safety Status Tracking** - User safety status reporting
- **Disaster Mapping** - Interactive disaster location mapping

### Communication
- **Chatbot Interface** - AI-powered disaster assistance using Gemini
- **User Messaging** - Internal messaging system
- **Broadcast Tools** - Emergency alert broadcasting

### Admin Features
- **Admin Dashboard** - Comprehensive admin control panel
- **User Management** - User administration and oversight
- **System Settings** - Platform configuration management

## 🛠️ Technology Stack

- **Frontend**: HTML5, CSS3, JavaScript (ES6+)
- **Backend**: Supabase (PostgreSQL, Auth, Edge Functions)
- **Additional Services**: Firebase
- **AI Integration**: Google Gemini API
- **Styling**: Bootstrap 5, Font Awesome, Custom CSS
- **Notifications**: SweetAlert2

## 📋 Prerequisites

Before setting up the project, ensure you have:

1. **Supabase Account** - [Create account](https://supabase.com)
2. **Firebase Account** - [Create account](https://firebase.google.com)
3. **Google Gemini API Key** - [Get API key](https://makersuite.google.com/app/apikey)
4. **Web Server** - For local development (Live Server, Python HTTP server, etc.)

## ⚙️ Setup Instructions

### 1. Clone the Repository
```bash
git clone <your-repository-url>
cd disaster-management-system
```

### 2. Supabase Setup

1. Create a new Supabase project
2. Run the SQL commands from `supabase_setup.sql` in your Supabase SQL Editor
3. Update `supabase-config.js` with your Supabase credentials:
   ```javascript
   window.SUPABASE_URL = 'your-supabase-url';
   window.SUPABASE_ANON_KEY = 'your-supabase-anon-key';
   ```

### 3. Firebase Setup

1. Create a new Firebase project
2. Enable Authentication and Firestore
3. Update `firebase-config.js` with your Firebase credentials:
   ```javascript
   window.FIREBASE_CONFIG = {
     apiKey: "your-api-key",
     authDomain: "your-project.firebaseapp.com",
     // ... other config
   };
   ```s

### 4. Gemini AI Setup

1. Deploy the Supabase Edge Function:
   ```bash
   supabase functions deploy gemini-chat
   ```
2. Set your Gemini API key as a secret:
   ```bash
   supabase secrets set GEMINI_API_KEY=your-gemini-api-key
   ```

### 5. Local Development

1. Start a local web server:
   ```bash
   # Using Python
   python -m http.server 8000
   
   # Using Node.js (if you have http-server installed)
   npx http-server
   
   # Using Live Server (VS Code extension)
   # Right-click on index.html and select "Open with Live Server"
   ```

2. Open your browser and navigate to `http://localhost:8000`

## 📁 Project Structure

```
disaster-management-system/
├── supabase/
│   ├── functions/
│   │   └── gemini-chat/
│   │       └── index.ts          # AI chatbot edge function
│   └── supabase_setup.sql        # Database schema
├── *.html                        # Main application pages
├── *.css                         # Styling files
├── supabase-config.js           # Supabase configuration
├── firebase-config.js           # Firebase configuration
└── README.md                    # This file
```

## 🔐 Security Considerations

⚠️ **Important**: Before pushing to GitHub, ensure you:

1. **Remove sensitive credentials** from config files
2. **Use environment variables** for API keys
3. **Set up proper CORS policies** in Supabase
4. **Enable Row Level Security (RLS)** on all tables
5. **Review and test all authentication flows**

## 🚀 Deployment

### Option 1: GitHub Pages
1. Push your code to GitHub
2. Enable GitHub Pages in repository settings
3. Select source branch (usually `main`)

### Option 2: Netlify
1. Connect your GitHub repository to Netlify
2. Set build command to empty (static site)
3. Set publish directory to root
4. Configure environment variables in Netlify dashboard

### Option 3: Vercel
1. Import your GitHub repository to Vercel
2. Configure as a static site
3. Set environment variables in Vercel dashboard

## 🔧 Configuration Files

### Environment Variables
Create a `.env` file (not committed to git) with:
```
SUPABASE_URL=your-supabase-url
SUPABASE_ANON_KEY=your-supabase-anon-key
FIREBASE_API_KEY=your-firebase-api-key
GEMINI_API_KEY=your-gemini-api-key
```

## 📱 Pages Overview

- `login_page.html` - User authentication
- `user_dashboard.html` - Main user interface
- `admin_dashboard.html` - Admin control panel
- `emergency_dashboard.html` - Emergency monitoring
- `broadcast_tool.html` - Emergency broadcasting
- `chatbot_interface.html` - AI assistant
- `disaster_map.html` - Disaster mapping
- `safety_status.html` - Safety reporting

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support, email your-email@example.com or create an issue in the GitHub repository.

## 🔄 Version History

- **v1.0.0** - Initial release with core disaster management features
- **v1.1.0** - Added AI chatbot integration
- **v1.2.0** - Enhanced broadcast system and user management
