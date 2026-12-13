/**
 * 
 */

/* ==========================================
   ROYAL FEAST - INTERACTIVE REVIEW SYSTEM
=========================================== */

document.addEventListener("DOMContentLoaded", function () {

    const ratingMessages = {

        1: "Poor Experience",

        2: "Fair Experience",

        3: "Good Experience",

        4: "Very Good Experience",

        5: "Excellent Royal Experience!"

    };


    /* ======================================
       HANDLE EACH REVIEW FORM SEPARATELY
    ====================================== */

    document.querySelectorAll(".royal-review-form")

        .forEach(function (form) {


            /* STAR RATING FEEDBACK */

            const stars = form.querySelectorAll(

                'input[type="radio"][name="rating"]'

            );

            const feedback = form.querySelector(

                ".rf-rating-feedback"

            );


            function updateRatingFeedback() {

                if (!feedback) {

                    return;

                }

                const selected = form.querySelector(

                    'input[name="rating"]:checked'

                );

                if (!selected) {

                    feedback.textContent =

                        "Select your star rating";

                    feedback.removeAttribute("data-rating");

                    return;

                }

                const rating = Number(selected.value);

                feedback.textContent =

                    ratingMessages[rating]

                    || "Select your star rating";

                feedback.dataset.rating = rating;

            }


            stars.forEach(function (star) {

                star.addEventListener(

                    "change",

                    updateRatingFeedback

                );

            });


            /* Initialize saved review rating */

            updateRatingFeedback();


            /* ==================================
               LIVE REVIEW CHARACTER COUNTER
            ================================== */

            const textarea = form.querySelector(

                'textarea[name="reviewText"]'

            );

            const counter = form.querySelector(

                ".rf-character-count"

            );


            function updateCharacterCount() {

                if (!textarea || !counter) {

                    return;

                }

                const maximum =

                    textarea.maxLength > 0

                    ? textarea.maxLength

                    : 1000;

                const length = textarea.value.length;

                counter.textContent =

                    length + " / " + maximum;

                counter.classList.toggle(

                    "near-limit",

                    length >= maximum * 0.9

                    && length < maximum

                );

                counter.classList.toggle(

                    "at-limit",

                    length >= maximum

                );

            }


            if (textarea) {

                textarea.addEventListener(

                    "input",

                    updateCharacterCount

                );

            }


            /* Initialize existing review text */

            updateCharacterCount();

        });

});