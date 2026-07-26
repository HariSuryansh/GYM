// Supabase Configuration
// Replace these with your actual Supabase credentials
// (Settings → API in your Supabase project)

const SUPABASE_URL = 'https://cmlbcqchhppxogcygosz.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNtbGJjcWNoaHBweG9nY3lnb3N6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODUwODU0NjMsImV4cCI6MjEwMDY2MTQ2M30.IRWCjtL0HeBhuEpqBwv085r4b-XXOSfmMFWDn6AF_4c';

// Initialize Supabase client
const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Loud, visible warning if someone forgot to configure their credentials —
// this used to fail silently and look exactly like a "login not working" bug.
if (SUPABASE_URL.includes('your-project') || SUPABASE_ANON_KEY.includes('your-anon-key')) {
    console.error(
        '%c⚠️ GymFlow is not configured!',
        'font-size: 16px; font-weight: bold; color: #ef4444;',
        '\nOpen js/supabase-config.js and replace SUPABASE_URL and SUPABASE_ANON_KEY ' +
        'with the values from your Supabase project (Settings → API).'
    );
    window.addEventListener('DOMContentLoaded', () => {
        const banner = document.createElement('div');
        banner.style.cssText = `
            position: fixed; top: 0; left: 0; right: 0; z-index: 99999;
            background: #ef4444; color: white; text-align: center;
            padding: 12px; font-family: sans-serif; font-size: 14px; font-weight: 600;
        `;
        banner.textContent = '⚠️ Supabase is not configured — edit js/supabase-config.js with your project URL and anon key.';
        document.body.prepend(banner);
    });
}

// Auth Helper Functions
const auth = {
    // Sign up with email verification
    async signUp(email, password, fullName, phone, role) {
        try {
            const { data, error } = await supabaseClient.auth.signUp({
                email: email,
                password: password,
                options: {
                    emailRedirectTo: `${window.location.origin}/auth/callback.html`,
                    data: {
                        full_name: fullName,
                        phone: phone,
                        role: role
                    }
                }
            });

            if (error) throw error;

            // Create profile
            if (data.user) {
                const { error: profileError } = await supabaseClient
                    .from('profiles')
                    .insert({
                        id: data.user.id,
                        email: email,
                        full_name: fullName,
                        phone: phone,
                        role: role
                    });

                if (profileError) throw profileError;

                // Create role-specific record
                if (role === 'member') {
                    const startDate = new Date();
                    const endDate = new Date();
                    endDate.setMonth(endDate.getMonth() + 1);

                    await supabaseClient.from('members').insert({
                        user_id: data.user.id,
                        membership_type: 'basic',
                        membership_start_date: startDate.toISOString().split('T')[0],
                        membership_end_date: endDate.toISOString().split('T')[0],
                        status: 'active'
                    });
                } else if (role === 'trainer') {
                    await supabaseClient.from('trainers').insert({
                        user_id: data.user.id,
                        specialization: [],
                        experience_years: 0,
                        certification: []
                    });
                }
            }

            return { success: true, message: 'Verification email sent! Please check your inbox.', data };
        } catch (error) {
            return { success: false, error: error.message };
        }
    },

    // Sign in
    async signIn(email, password) {
        try {
            const { data, error } = await supabaseClient.auth.signInWithPassword({
                email: email,
                password: password
            });

            if (error) throw error;

            // Get user profile
            const { data: profile, error: profileError } = await supabaseClient
                .from('profiles')
                .select('*')
                .eq('id', data.user.id)
                .single();

            if (profileError) throw profileError;

            return { success: true, user: data.user, profile };
        } catch (error) {
            return { success: false, error: error.message };
        }
    },

    // Sign out
    async signOut() {
        const { error } = await supabaseClient.auth.signOut();
        if (error) return { success: false, error: error.message };
        return { success: true };
    },

    // Get current user
    async getCurrentUser() {
        const { data: { user } } = await supabaseClient.auth.getUser();
        if (!user) return null;

        const { data: profile } = await supabaseClient
            .from('profiles')
            .select('*')
            .eq('id', user.id)
            .single();

        return { user, profile };
    },

    // Check if user is authenticated
    async isAuthenticated() {
        const { data: { user } } = await supabaseClient.auth.getUser();
        return !!user;
    }
};

// Toast Notifications
const toast = {
    show(message, type = 'info') {
        const toastContainer = document.getElementById('toast-container') || this.createContainer();
        
        const toastEl = document.createElement('div');
        toastEl.className = `toast toast-${type} fade-in-down`;
        toastEl.innerHTML = `
            <div class="toast-content">
                <span class="toast-icon">${this.getIcon(type)}</span>
                <span class="toast-message">${message}</span>
            </div>
        `;
        
        toastContainer.appendChild(toastEl);
        
        setTimeout(() => {
            toastEl.style.animation = 'fadeInUp 0.3s ease-out reverse';
            setTimeout(() => toastEl.remove(), 300);
        }, 4000);
    },

    createContainer() {
        const container = document.createElement('div');
        container.id = 'toast-container';
        container.className = 'toast-container';
        document.body.appendChild(container);
        return container;
    },

    getIcon(type) {
        const icons = {
            success: '✓',
            error: '✕',
            warning: '⚠',
            info: 'ℹ'
        };
        return icons[type] || icons.info;
    },

    success(message) {
        this.show(message, 'success');
    },

    error(message) {
        this.show(message, 'error');
    },

    warning(message) {
        this.show(message, 'warning');
    },

    info(message) {
        this.show(message, 'info');
    }
};

// Loading Indicator
const loading = {
    show() {
        const loader = document.createElement('div');
        loader.id = 'global-loader';
        loader.className = 'global-loader';
        loader.innerHTML = '<div class="spinner"></div>';
        document.body.appendChild(loader);
    },

    hide() {
        const loader = document.getElementById('global-loader');
        if (loader) loader.remove();
    }
};

// Utility Functions
function redirectToDashboard(role) {
    const dashboards = {
        owner: 'owner.html',
        trainer: 'trainer.html',
        member: 'member.html'
    };
    const target = dashboards[role] || 'member.html';
    // Called from pages inside /auth/, so dashboards live one level up
    const inAuthFolder = window.location.pathname.includes('/auth/');
    window.location.href = (inAuthFolder ? '../dashboard/' : 'dashboard/') + target;
}

function formatDate(dateString) {
    return new Date(dateString).toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    });
}

function formatCurrency(amount) {
    return new Intl.NumberFormat('en-IN', {
        style: 'currency',
        currency: 'INR'
    }).format(amount);
}
