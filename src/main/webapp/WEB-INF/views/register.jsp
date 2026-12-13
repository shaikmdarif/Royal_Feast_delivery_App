<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
    <%!

    String esc(Object value) {

        if (value == null) {
            return "";
        }

        return value.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Join Royal Feast | Create Account</title>

    <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/auth.css?v=4">
</head>

<body>

<div class="auth-page">

    <a href="${pageContext.request.contextPath}/index.jsp"
       class="back-home">← Back to Home</a>

    <div class="auth-container">

        <!-- LEFT IMAGE SECTION -->

        <div class="auth-image rf-pointer">

    <div class="rf-auth-background"
         aria-hidden="true"></div>

    <div class="image-overlay"></div>

    <div class="rf-auth-spotlight"
         aria-hidden="true"></div>

    <div class="image-content">

                <div class="royal-symbol">♛</div>

                <span class="image-subtitle">
                    A WORLD OF EXQUISITE TASTE
                </span>

                <h1>
                    Welcome To<br>
                    The Art Of<br>
                    <span>Royal Dining.</span>
                </h1>

                <p>
                    Discover extraordinary food, unforgettable
                    flavours and a dining experience fit for royalty.
                </p>

                <div class="image-bottom">
                    ✦ YOUR TABLE IS WAITING ✦
                </div>

            </div>

        </div>


        <!-- RIGHT REGISTRATION FORM -->

        <div class="auth-form rf-pointer">

            <div class="form-brand">
                <span>♛</span>
                ROYAL <b>FEAST</b>
            </div>

            <div class="form-heading">

                <span class="form-subtitle">
                    BECOME PART OF OUR FAMILY
                </span>

                <h2>Create Your <span>Account</span></h2>

                <p>
                    Join us and enjoy a world of delicious experiences.
                </p>

            </div>


            <!-- SUCCESS MESSAGE -->

            <% if ("1".equals(request.getParameter("success"))) { %>

                <div class="success-message">
                    Registration successful! Your account has been created.
                    You can now sign in.
                </div>

            <% } %>


            <!-- ERROR MESSAGE -->

            <% if (request.getAttribute("errorMessage") != null) { %>

                <div class="error-message">
                    <%= esc(request.getAttribute("errorMessage")) %>
                </div>

            <% } %>


            <form action="${pageContext.request.contextPath}/register"
                  method="post" id="registerForm">

                <div class="input-group">

                    <label for="username">Full Name</label>

                    <input type="text"
                           id="username"
                           name="username"
                           placeholder="Enter your full name"
                           value="<%= esc(request.getAttribute("username")) %>"
                           maxlength="100"
                           autocomplete="name"
                           required>

                </div>


                <div class="input-group">

                    <label for="email">Email Address</label>

                    <input type="email"
                           id="email"
                           name="email"
                           placeholder="Enter your email"
                           value="<%= esc(request.getAttribute("email")) %>"
                           maxlength="150"
                           autocomplete="email"
                           required>

                </div>


                <div class="input-row">

                    <div class="input-group">

                        <label for="password">Password</label>

                        <input type="password"
       id="password"
       name="password"
       placeholder="Minimum 15 characters"
       minlength="15"
       maxlength="128"
       autocomplete="new-password"
       required>

                    </div>

                    <div class="input-group">

                        <label for="confirmPassword">Confirm Password</label>

                        <input type="password"
       id="confirmPassword"
       name="confirmPassword"
       placeholder="Confirm password"
       minlength="15"
       maxlength="128"
       autocomplete="new-password"
       required>

                    </div>

                </div>


                <div class="input-group">

                    <label for="address">Delivery Address</label>

                    <textarea id="address"
          name="address"
          placeholder="Enter your complete delivery address"
          maxlength="500"
          autocomplete="street-address"
          required><%= esc(request.getAttribute("address")) %></textarea>

                </div>


                <div class="terms">
                    <input type="checkbox" id="terms" required>

                    <label for="terms">
                        I agree to the Terms and Conditions.
                    </label>
                </div>


                <button type="submit" class="submit-btn">
                    CREATE MY ACCOUNT <span>→</span>
                </button>


                <p class="login-text">
                    Already a member?

                    <a href="${pageContext.request.contextPath}/login">
                        Sign In
                    </a>
                </p>

            </form>


            <div class="secure-note">
                ✦ EXPERIENCE FOOD, THE ROYAL WAY ✦
            </div>

        </div>

    </div>

</div>

<script>
    const form = document.getElementById("registerForm");

    form.addEventListener("submit", function(event) {

        const password = document.getElementById("password").value;
        const confirmPassword =
            document.getElementById("confirmPassword").value;

        if (password !== confirmPassword) {
            event.preventDefault();
            alert("Passwords do not match!");
        }

    });
</script>

<script src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>

</body>
</html>
