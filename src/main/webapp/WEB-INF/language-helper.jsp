<%@ page import="com.util.LanguageUtil" %>
<%!
    public String t(String key, HttpSession session) {
        String lang = (String) session.getAttribute("userLanguage");
        if (lang == null) lang = "en";
        return LanguageUtil.translate(key, lang);
    }
%>
