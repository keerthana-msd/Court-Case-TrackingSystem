<%
    // Apply theme from session
    String userTheme = (String) session.getAttribute("userTheme");
    if (userTheme == null) {
        userTheme = "light";
    }
%>
<script>
    // Apply theme immediately to prevent flash
    (function() {
        var theme = '<%= userTheme %>';
        if (theme === 'dark') {
            document.documentElement.classList.add('dark-theme');
            if (document.body) document.body.classList.add('dark-theme');
        }
    })();
</script>
