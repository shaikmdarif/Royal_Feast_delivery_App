<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.User" %>

<%!
    String esc(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
%>

<%
    User user =
        (User) request.getAttribute("profileUser");

    if (user == null) {

        response.sendRedirect(
            request.getContextPath() + "/profile"
        );

        return;
    }

    String username =
        user.getUsername() == null
        ? "" : user.getUsername();

    String initial =
        username.trim().isEmpty()
        ? "R"
        : username.trim().substring(0, 1).toUpperCase();

    String errorMessage =
        (String) request.getAttribute("errorMessage");

    String csrfToken =
        (String) request.getAttribute("csrfToken");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Edit Profile</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/profile.css">

</head>

<body class="rf-edit-page">

    <!-- NAVIGATION BAR -->

    <header class="rf-edit-navbar">

        <a class="rf-edit-brand"
           href="${pageContext.request.contextPath}/home">

            ♛ ROYAL FEAST

        </a>

        <a class="rf-edit-back"
           href="${pageContext.request.contextPath}/profile">

            ← My Profile

        </a>

    </header>


    <!-- MAIN CONTAINER -->

    <main class="rf-edit-container">

        <div class="rf-edit-intro">

            <span class="rf-edit-eyebrow">

                ✦ YOUR ROYAL IDENTITY ✦

            </span>

            <h1>Edit My Profile</h1>

            <p>
                Personalize your royal dining experience.
                Keep your account information up to date.
            </p>

        </div>


        <section class="rf-edit-card">

            <!-- PROFILE HEADER -->

            <div class="rf-edit-user">

                <div class="rf-edit-avatar">

                    <%= esc(initial) %>

                    <span>♛</span>

                </div>

                <div class="rf-edit-user-info">

                    <span class="rf-edit-eyebrow">

                        YOUR ROYAL ACCOUNT

                    </span>

                    <h2><%= esc(username) %></h2>

                    <p>Royal Feast Customer</p>

                    <span class="rf-edit-active">

                        ● Active Session

                    </span>

                </div>

            </div>

            <div class="rf-edit-divider"></div>


            <!-- ERROR MESSAGE -->

            <% if (errorMessage != null) { %>

                <div class="rf-edit-error" role="alert">

                    ⚠ <%= esc(errorMessage) %>

                </div>

            <% } %>


            <!-- PROFILE FORM -->

            <form method="post"
                  action="${pageContext.request.contextPath}/edit-profile"
                  class="rf-edit-form">


                <!-- CSRF PROTECTION -->

                <input type="hidden"
                       name="csrfToken"
                       value="<%= esc(csrfToken) %>">


                <!-- PERSONAL INFORMATION -->

                <div class="rf-edit-section-title">

                    <span>♙</span>

                    <h2>Personal Information</h2>

                </div>


                <!-- FULL NAME -->

                <div class="rf-edit-field">

                    <label for="username">

                        Full Name
                        <span>*</span>

                    </label>

                    <input type="text"
                           id="username"
                           name="username"
                           value="<%= esc(username) %>"
                           placeholder="Enter your full name"
                           minlength="2"
                           maxlength="100"
                           autocomplete="name"
                           required>

                    <small>
                        Your name as displayed on Royal Feast.
                    </small>

                </div>


                <!-- EMAIL ADDRESS -->

                <div class="rf-edit-field">

                    <label for="email">

                        Email Address
                        <span>*</span>

                    </label>

                    <input type="email"
                           id="email"
                           name="email"
                           value="<%= esc(user.getEmail()) %>"
                           placeholder="Enter your email"
                           maxlength="150"
                           autocomplete="email"
                           required>

                    <small>
                        This email is also used to sign in
                        to your account.
                    </small>

                </div>


                <!-- DELIVERY ADDRESS -->

                <div class="rf-edit-field">

                    <label for="address">

                        Delivery Address

                    </label>

                    <textarea id="address"
                              name="address"
                              rows="4"
                              maxlength="500"
                              autocomplete="street-address"
                              placeholder="Enter your delivery address"><%= esc(user.getAddress()) %></textarea>

                    <small>
                        Your preferred delivery address.
                        Maximum 500 characters.
                    </small>

                </div>


                <!-- READ ONLY ACCOUNT INFORMATION -->

                <div class="rf-edit-readonly-grid">

                    <div class="rf-edit-field">

                        <label>Customer ID</label>

                        <div class="rf-edit-readonly">

                            #RFC-<%= String.format(
                                "%04d", user.getUserId()
                            ) %>

                        </div>

                    </div>

                    <div class="rf-edit-field">

                        <label>Account Role</label>

                        <div class="rf-edit-readonly">

                            ♛ Customer

                        </div>

                    </div>

                </div>


                <!-- SECURITY NOTICE -->

                <div class="rf-edit-security">

                    <div class="rf-edit-security-icon">

                        ◈

                    </div>

                    <div>

                        <h3>Your Account Security</h3>

                        <p>
                            Your customer ID, account role
                            and membership information
                            cannot be modified here.
                            Your password remains unchanged.
                        </p>

                    </div>

                </div>


                <!-- ACTION BUTTONS -->

                <div class="rf-edit-actions">

                    <button type="submit"
                            class="rf-edit-save">

                        ✓ Save Profile Changes

                    </button>

                    <a class="rf-edit-cancel"
                       href="${pageContext.request.contextPath}/profile">

                        Cancel &amp; Return to Profile

                    </a>

                </div>

            </form>

            <p class="rf-edit-note">

                ✦ EXCEPTIONAL TASTE · ROYAL EXPERIENCE ✦

            </p>

        </section>

    </main>


    <!-- FOOTER -->

    <footer class="rf-edit-footer">

        <h2>♛ ROYAL FEAST</h2>

        <p>
            Exceptional Taste. Extraordinary Experience.
        </p>

    </footer>

</body>

</html>