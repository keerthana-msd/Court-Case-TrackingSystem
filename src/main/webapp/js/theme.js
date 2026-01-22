// Theme management
function applyTheme() {
    // Get theme from body data attribute set by JSP
    const theme = document.body.getAttribute('data-theme') || 'light';
    if (theme === 'dark') {
        document.body.classList.add('dark-theme');
        document.documentElement.classList.add('dark-theme');
    } else {
        document.body.classList.remove('dark-theme');
        document.documentElement.classList.remove('dark-theme');
    }
}

// Apply theme immediately when script loads
(function() {
    // This runs immediately when the script is loaded
    const theme = document.body.getAttribute('data-theme') || 'light';
    if (theme === 'dark') {
        document.body.classList.add('dark-theme');
        document.documentElement.classList.add('dark-theme');
    }
})();

// Also apply theme on DOM content loaded as backup
document.addEventListener('DOMContentLoaded', applyTheme);
