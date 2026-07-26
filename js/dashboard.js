// Dashboard JavaScript

// Check authentication on page load
window.addEventListener('DOMContentLoaded', async () => {
    try {
        const { data: { session }, error: sessionError } = await supabaseClient.auth.getSession();

        if (sessionError || !session) {
            console.log('No active session, redirecting to sign in');
            window.location.href = '../auth/signin.html';
            return;
        }

        await loadUserData(session.user);
    } catch (error) {
        console.error('Auth check failed:', error);
        window.location.href = '../auth/signin.html';
    }
});

// Load user data
async function loadUserData(user) {
    try {
        const { data: profile, error: profileError } = await supabaseClient
            .from('profiles')
            .select('*')
            .eq('id', user.id)
            .single();

        if (profileError || !profile) {
            toast.error('No profile found for this account. Run supabase-fix.sql in Supabase, then sign in again.');
            return;
        }

        const userNameEl = document.getElementById('user-name');
        const welcomeNameEl = document.getElementById('welcome-name');
        if (userNameEl) userNameEl.textContent = profile.full_name;
        if (welcomeNameEl) welcomeNameEl.textContent = profile.full_name;

        if (profile.role === 'member') {
            await loadMemberData(user.id);
        }
    } catch (error) {
        console.error('Error loading user data:', error);
        toast.error('Failed to load user data');
    }
}

// Load member data
async function loadMemberData(userId) {
    try {
        const { data: memberData, error: memberError } = await supabaseClient
            .from('members')
            .select('*')
            .eq('user_id', userId)
            .single();

        if (memberError) throw memberError;

        if (memberData) {
            const typeEl = document.getElementById('membership-type');
            const statusEl = document.getElementById('membership-status');
            const sinceEl = document.getElementById('member-since');
            const untilEl = document.getElementById('valid-until');
            const daysEl = document.getElementById('days-remaining');

            if (typeEl) {
                typeEl.textContent =
                    `${memberData.membership_type.charAt(0).toUpperCase() + memberData.membership_type.slice(1)} Membership`;
            }
            if (statusEl) statusEl.textContent = memberData.status;
            if (sinceEl) sinceEl.textContent = formatDate(memberData.created_at);
            if (untilEl) untilEl.textContent = formatDate(memberData.membership_end_date);

            if (daysEl) {
                const daysRemaining = Math.ceil(
                    (new Date(memberData.membership_end_date) - new Date()) / (1000 * 60 * 60 * 24)
                );
                daysEl.textContent = `${Math.max(0, daysRemaining)} Days`;
            }

            await loadTodayLog(memberData.id);
        }
    } catch (error) {
        console.error('Error loading member data:', error);
        toast.error('Could not load your membership record.');
    }
}

// Load today's log
async function loadTodayLog(memberId) {
    try {
        const today = new Date().toISOString().split('T')[0];

        const { data: logData } = await supabaseClient
            .from('daily_logs')
            .select('*')
            .eq('member_id', memberId)
            .eq('log_date', today)
            .maybeSingle();

        if (logData) {
            const map = {
                'calories-consumed': logData.calories_consumed,
                'calories-burned': logData.calories_burned,
                'water-intake': logData.water_intake_ml,
                'weight': logData.weight_kg
            };
            Object.entries(map).forEach(([id, value]) => {
                const el = document.getElementById(id);
                if (el) el.textContent = value || 0;
            });
        }
    } catch (error) {
        console.log('No log data for today yet');
    }
}

// Update stat
async function updateStat(statType) {
    const labels = {
        calories_consumed: 'Calories Consumed',
        calories_burned: 'Calories Burned',
        water_intake: 'Water Intake (ml)',
        weight: 'Weight (kg)'
    };

    const value = prompt(`Enter ${labels[statType]}:`);
    if (!value) return;

    const numValue = parseFloat(value);
    if (isNaN(numValue)) {
        toast.error('Please enter a valid number');
        return;
    }

    loading.show();

    try {
        const { data: { session } } = await supabaseClient.auth.getSession();
        if (!session) throw new Error('Not signed in');

        const { data: memberData, error: memberError } = await supabaseClient
            .from('members')
            .select('id')
            .eq('user_id', session.user.id)
            .single();

        if (memberError || !memberData) throw new Error('Member record not found');

        const today = new Date().toISOString().split('T')[0];

        const { data: existingLog } = await supabaseClient
            .from('daily_logs')
            .select('id')
            .eq('member_id', memberData.id)
            .eq('log_date', today)
            .maybeSingle();

        let fieldName = statType;
        if (statType === 'water_intake') fieldName = 'water_intake_ml';
        if (statType === 'weight') fieldName = 'weight_kg';

        let saveError;
        if (existingLog) {
            const { error } = await supabaseClient
                .from('daily_logs')
                .update({ [fieldName]: numValue })
                .eq('id', existingLog.id);
            saveError = error;
        } else {
            const { error } = await supabaseClient
                .from('daily_logs')
                .insert({
                    member_id: memberData.id,
                    log_date: today,
                    [fieldName]: numValue
                });
            saveError = error;
        }

        if (saveError) throw saveError;

        const displayId = statType.replace(/_/g, '-');
        const el = document.getElementById(displayId);
        if (el) el.textContent = numValue;

        toast.success('Updated successfully!');
    } catch (error) {
        console.error('Error updating stat:', error);
        toast.error(error.message || 'Failed to update');
    } finally {
        loading.hide();
    }
}

// Logout
const logoutBtn = document.getElementById('logout-btn');
if (logoutBtn) {
    logoutBtn.addEventListener('click', async () => {
        try {
            loading.show();
            const { error } = await supabaseClient.auth.signOut();
            if (error) throw error;
            loading.hide();
            toast.success('Logged out successfully');
            setTimeout(() => {
                window.location.href = '../index.html';
            }, 400);
        } catch (error) {
            loading.hide();
            console.error('Logout error:', error);
            toast.error('Logout failed');
        }
    });
}

// Chatbot trigger
const chatbotBtn = document.getElementById('chatbot-btn');
if (chatbotBtn) {
    chatbotBtn.addEventListener('click', () => {
        toast.info('Chatbot feature coming soon!');
    });
}
