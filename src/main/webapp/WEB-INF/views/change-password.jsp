<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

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

    <title>Royal Feast | Change Password</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/profile.css">

</head>

<body class="cp-page">

    <!-- NAVIGATION BAR -->

    <header class="cp-navbar">

        <a class="cp-brand"
           href="${pageContext.request.contextPath}/home">

            ♛ ROYAL FEAST

        </a>

        <a class="cp-back-link"
           href="${pageContext.request.contextPath}/profile">

            ← My Profile

        </a>

    </header>


    <!-- MAIN CONTAINER -->

    <main class="cp-container">


        <!-- PAGE HEADING -->

        <section class="cp-page-heading">

            <span class="cp-eyebrow">

                ✦ PROTECT YOUR ROYAL ACCOUNT ✦

            </span>

            <h1>Change Password</h1>

            <p>

                Keep your Royal Feast account
                safe and secure.

            </p>

        </section>


        <!-- PASSWORD CARD -->

        <section class="cp-card">


            <!-- CARD HEADING -->

            <div class="cp-card-heading">

                <div class="cp-heading-icon">

                    ⚿

                </div>

                <div>

                    <span class="cp-eyebrow">

                        YOUR ROYAL SECURITY

                    </span>

                    <h2>Account Security</h2>

                    <p>Update your account password.</p>

                </div>

            </div>


            <div class="cp-divider"></div>


            <!-- ERROR MESSAGE -->

            <% if (errorMessage != null) { %>

                <div class="cp-error" role="alert">

                    <span>⚠</span>

                    <div>

                        <strong>Unable to Update Password</strong>

                        <p><%= esc(errorMessage) %></p>

                    </div>

                </div>

            <% } %>


            <!-- CHANGE PASSWORD FORM -->

            <form method="post"
                  action="${pageContext.request.contextPath}/change-password"
                  class="cp-form">


                <!-- CSRF SECURITY TOKEN -->

                <input type="hidden"
                       name="csrfToken"
                       value="<%= esc(csrfToken) %>">


                <!-- CURRENT PASSWORD -->

                <div class="cp-input-group">

                    <label for="currentPassword">

                        Current Password
                        <span>*</span>

                    </label>

                    <div class="cp-input-wrapper">

                        <span class="cp-field-icon">⚿</span>

                        <input type="password"
                               id="currentPassword"
                               name="currentPassword"
                               placeholder="Enter your current password"
                               autocomplete="current-password"
                               maxlength="255"
                               required>

                    </div>

                    <small>

                        Enter your existing account password.

                    </small>

                </div>


                <!-- NEW PASSWORD -->

                <div class="cp-input-group">

                    <label for="newPassword">

                        New Password
                        <span>*</span>

                    </label>

                    <div class="cp-input-wrapper">

                        <span class="cp-field-icon">⚿</span>

                        <input type="password"
                               id="newPassword"
                               name="newPassword"
                               placeholder="Enter your new password"
                               autocomplete="new-password"
                               minlength="15"
                               maxlength="128"
                               required>

                    </div>

                    <small>

                        Choose a strong and unique password.

                    </small>

                </div>


                <!-- CONFIRM PASSWORD -->

                <div class="cp-input-group">

                    <label for="confirmPassword">

                        Confirm New Password
                        <span>*</span>

                    </label>

                    <div class="cp-input-wrapper">

                        <span class="cp-field-icon">⚿</span>

                        <input type="password"
                               id="confirmPassword"
                               name="confirmPassword"
                               placeholder="Re-enter your new password"
                               autocomplete="new-password"
                               minlength="15"
                               maxlength="128"
                               required>

                    </div>

                </div>


                <!-- PASSWORD REQUIREMENTS -->

                <div class="cp-requirements">

                    <div class="cp-requirements-heading">

                        <span>◇</span>

                        <h3>Password Requirements</h3>

                    </div>

                    <ul>

                        <li>
                            Minimum 15 characters
                        </li>

                        <li>
                            Maximum 128 characters
                        </li>

                        <li>
                            Must differ from your current password
                        </li>

                        <li>
                            Both new passwords must match
                        </li>

                    </ul>

                </div>


                <!-- SECURITY INFORMATION -->

                <div class="cp-security-note">

                    <span>♛</span>

                    <p>

                        For your account security,
                        you will be signed out after
                        successfully changing your password.

                        Please sign in again using your
                        new password.

                    </p>

                </div>


                <!-- ACTION BUTTONS -->

                <div class="cp-actions">

                    <button type="submit"
                            class="cp-submit-button">

                        Update My Password →

                    </button>

                    <a class="cp-cancel-button"
                       href="${pageContext.request.contextPath}/profile">

                        Cancel & Return to Profile

                    </a>

                </div>

            </form>


            <p class="cp-secure-caption">

                ✦ YOUR SECURITY · OUR PRIORITY ✦

            </p>

        </section>

    </main>


    <!-- FOOTER -->

    <footer class="cp-footer">

        <h3>♛ ROYAL FEAST</h3>

        <p>

            Exceptional Taste.
            Extraordinary Experience.

        </p>

    </footer>

</body>

</html>