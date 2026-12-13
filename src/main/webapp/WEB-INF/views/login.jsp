<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%!
    // Prevent HTML injection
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
    // Read password change success notification

    boolean passwordChanged = Boolean.TRUE.equals(
        session.getAttribute("passwordChanged")
    );

    // Display notification only once

    if (passwordChanged) {
        session.removeAttribute("passwordChanged");
    }

    response.setHeader("Cache-Control", "no-store");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Customer Login</title>

    <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/auth.css?v=4">

</head>

<body>

<div class="auth-page">

    <!-- BACK TO HOME -->

    <a href="${pageContext.request.contextPath}/index.jsp"
       class="back-home">

        ← Back to Home

    </a>


    <div class="auth-container login-container">

        <!-- ====================================
             LEFT IMAGE SECTION
        ===================================== -->

        <div class="auth-image login-image rf-pointer">
        <div class="rf-auth-background"
     aria-hidden="true"></div>

<div class="image-overlay"></div>

<div class="rf-auth-spotlight"
     aria-hidden="true"></div>

            <div class="image-overlay"></div>

            <div class="image-content">

                <div class="royal-symbol">♛</div>

                <span class="image-subtitle">

                    WELCOME BACK TO ROYAL FEAST

                </span>

                <h1>

                    Every Meal<br>
                    Deserves A<br>
                    <span>Royal Touch.</span>

                </h1>

                <p>

                    Your favourite flavours, exceptional dining
                    and delightful experiences are waiting for you.

                </p>

                <div class="image-bottom">

                    ✦ TASTE THE ROYAL DIFFERENCE ✦

                </div>

            </div>

        </div>


        <!-- ====================================
             RIGHT LOGIN FORM
        ===================================== -->

        <div class="auth-form login-form rf-pointer">

            <!-- BRAND -->

            <div class="form-brand">

                <span>♛</span>

                ROYAL <b>FEAST</b>

            </div>


            <!-- LOGIN HEADING -->

            <div class="form-heading">

                <span class="form-subtitle">

                    YOUR ROYAL EXPERIENCE CONTINUES

                </span>

                <h2>Welcome <span>Back!</span></h2>

                <p>

                    Sign in to explore your delicious world.

                </p>

            </div>


            <!-- ====================================
                 LOGIN ERROR MESSAGE
            ===================================== -->

            <% if (request.getAttribute("errorMessage")
                    != null) { %>

                <div class="error-message" role="alert">

                    <%= esc(String.valueOf(
                        request.getAttribute("errorMessage")
                    )) %>

                </div>

            <% } %>


            <!-- ====================================
                 PASSWORD CHANGE SUCCESS MESSAGE
            ===================================== -->

            <% if (passwordChanged) { %>

                <div class="password-success-message"
                     role="status">

                    <div class="password-success-icon"
                         aria-hidden="true">

                        ✓

                    </div>

                    <div class="password-success-content">

                        <h4>
                            Password Updated Successfully!
                        </h4>

                        <p>

                            Your royal account password has
                            been changed successfully.

                            Please sign in using your new
                            password.

                        </p>

                    </div>

                </div>

            <% } %>


            <!-- ====================================
                 LOGIN FORM
            ===================================== -->

            <form action="${pageContext.request.contextPath}/login"
                  method="post">


                <!-- EMAIL ADDRESS -->

                <div class="input-group">

                    <label for="email">

                        Email Address

                    </label>

                    <input type="email"
                           id="email"
                           name="email"
                           placeholder="Enter your registered email"
                           maxlength="150"
                           autocomplete="email"
                           required>

                </div>


                <!-- PASSWORD -->

                <div class="input-group">

                    <label for="password">

                        Password

                    </label>

                    <input type="password"
                           id="password"
                           name="password"
                           placeholder="Enter your password"
                           autocomplete="current-password"
                           required>

                </div>


                <!-- SIGN IN BUTTON -->

                <button type="submit"
                        class="submit-btn">

                    SIGN IN TO YOUR ACCOUNT

                    <span>→</span>

                </button>


                <!-- REGISTRATION LINK -->

                <p class="login-text">

                    Don't have an account?

                    <a href="${pageContext.request.contextPath}/register">

                        Create Account

                    </a>

                </p>

            </form>


            <!-- FOOTER NOTE -->

            <div class="secure-note">

                ✦ EXPERIENCE FOOD, THE ROYAL WAY ✦

            </div>

        </div>

    </div>

</div>

<script src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>

</body>

</html>