<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="com.food.model.*,java.util.*" %>
<%!
    String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;")
            .replace("<", "&lt;").replace(">", "&gt;")
            .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    User customer = (User) request.getAttribute("customer");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    if (customer == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    if (categories == null) categories = Collections.emptyList();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Royal Feast | Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
</head>
<body class="dashboard-page">
    <header class="navbar royal-navbar">
    <span class="nav-orb nav-orb-left" aria-hidden="true"></span>
    <span class="nav-orb nav-orb-right" aria-hidden="true"></span>

    <a class="logo royal-logo" href="${pageContext.request.contextPath}/home">
        <span class="logo-icon">♛</span>
        <span class="logo-text-wrap">
            <span class="logo-text-main">ROYAL <b>FEAST</b></span>
            <span class="logo-text-sub">Luxury Dining Experience</span>
        </span>
    </a>

    <nav class="nav-links royal-nav-links" aria-label="Main navigation">
        <a href="${pageContext.request.contextPath}/home">Home</a>
        <a href="${pageContext.request.contextPath}/restaurants">Restaurants</a>
        <a href="${pageContext.request.contextPath}/menu">Menu</a>
        <a class="active" aria-current="page"
           href="${pageContext.request.contextPath}/customer/dashboard">Dashboard</a>
        <a href="${pageContext.request.contextPath}/cart">Cart</a>
        <a href="${pageContext.request.contextPath}/profile">♙ My Profile</a>
    </nav>

    <form method="post" action="${pageContext.request.contextPath}/logout" class="logout-form">
        <button class="logout-btn royal-logout-btn" type="submit">Logout</button>
    </form>
</header>
    <main>
        <section class="dashboard-hero" aria-labelledby="dashboard-title">
            <div class="dashboard-banner" aria-hidden="true"></div>
            <div class="dashboard-overlay" aria-hidden="true"></div>
            <div class="dashboard-particles" aria-hidden="true"><span>✦</span><span>✧</span><span>✦</span></div>
            <div class="dashboard-content">
                <span class="section-subtitle">YOUR ROYAL EXPERIENCE</span>
                <h1 id="dashboard-title">Welcome, <%= esc(customer.getUsername()) %>!</h1>
                <p>Discover delicious food and enjoy your royal dining experience.</p>
                <div class="hero-buttons">
                    <a class="primary-btn" href="${pageContext.request.contextPath}/menu">Explore Menu</a>
                    <a class="secondary-btn" href="${pageContext.request.contextPath}/restaurants">Discover Restaurants</a>
                </div>
            </div>
            <span class="dashboard-caption" aria-hidden="true">✦ EXCEPTIONAL TASTE · ROYAL EXPERIENCE</span>
        </section>
        <section class="specialties-section" id="exploreCategories" aria-labelledby="categories-title">
            <div class="explore-glow" aria-hidden="true"></div>
            <span class="explore-ornament ornament-left" aria-hidden="true">✧</span>
            <span class="explore-ornament ornament-right" aria-hidden="true">✧</span>
            <div class="section-heading">
                <span class="section-subtitle explore-kicker">✦ CURATED FOR YOUR ROYAL TASTE ✦</span>
                <h2 id="categories-title">Explore Food <em>Categories</em></h2>
                <div class="explore-divider" aria-hidden="true">◆</div>
                <p>Discover extraordinary flavours. Every cuisine tells a royal story.</p>
            </div>
            <div class="category-filter">
                <a class="filter-btn explore-all" href="${pageContext.request.contextPath}/menu">♛ All Food</a>
                <% for (Category c : categories) { %>
                    <a class="filter-btn" href="${pageContext.request.contextPath}/menu?category=<%= c.getCategoryId() %>"><%= esc(c.getCategoryName()) %></a>
                <% } %>
            </div>
            <p class="explore-caption">FRESH FLAVOURS · EXCEPTIONAL TASTE · ROYAL EXPERIENCE</p>
        </section>
    </main>
    <footer class="footer royal-footer">
    <span class="footer-orb footer-orb-left" aria-hidden="true"></span>
    <span class="footer-orb footer-orb-right" aria-hidden="true"></span>

    <div class="footer-top">
        <div class="footer-brand">
            <h3>♛ Royal Feast</h3>
            <p>
                Exceptional taste, elegant ambience and a truly royal dining experience.
            </p>
        </div>

        <div class="footer-links-group">
            <h4>Quick Links</h4>
            <div class="footer-links">
                <a href="${pageContext.request.contextPath}/home">Home</a>
                <a href="${pageContext.request.contextPath}/restaurants">Restaurants</a>
                <a href="${pageContext.request.contextPath}/menu">Menu</a>
                <a href="${pageContext.request.contextPath}/cart">Cart</a>
                <a href="${pageContext.request.contextPath}/profile">My Profile</a>
            </div>
        </div>

        <div class="footer-note-card">
            <span class="footer-note-title">Royal Signature</span>
            <p>Fresh flavours • Premium quality • Memorable experience</p>
        </div>
    </div>

    <div class="footer-bottom">
        <p>© 2026 Royal Feast. All rights reserved.</p>
        <span>Crafted for your royal cravings ✦</span>
    </div>
</footer>
    <script>
    (() => {
        const section = document.getElementById('exploreCategories');
        const enabled = window.matchMedia('(hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference)');
        if (!section) return;
        let frame = 0;
        section.addEventListener('pointermove', event => {
            if (!enabled.matches || event.pointerType !== 'mouse') return;
            const x = event.clientX, y = event.clientY;
            cancelAnimationFrame(frame);
            frame = requestAnimationFrame(() => {
                const rect = section.getBoundingClientRect();
                section.style.setProperty('--explore-x', (x - rect.left) + 'px');
                section.style.setProperty('--explore-y', (y - rect.top) + 'px');
                section.classList.add('pointer-active');
            });
        }, { passive: true });
        section.addEventListener('pointerleave', () => {
            cancelAnimationFrame(frame);
            section.classList.remove('pointer-active');
        });
    })();
    </script>
</body>
</html>
