/**
 * 
 */
/* ==========================================
   ROYAL FEAST - MOUSE POINTER ANIMATION
=========================================== */

(function () {

    "use strict";

    const motionAllowed = window.matchMedia(
        "(prefers-reduced-motion: no-preference) and " +
        "(hover: hover) and (pointer: fine)"
    );

    const elements = document.querySelectorAll(
        ".rf-pointer, .restaurant-hero, .menu-hero"
    );

    elements.forEach(function (element) {

        let frame = null;

        let mouseX = 0;
        let mouseY = 0;

        element.addEventListener(
            "pointermove",
            function (event) {

                if (!motionAllowed.matches ||
                    event.pointerType !== "mouse") {

                    return;

                }

                mouseX = event.clientX;
                mouseY = event.clientY;

                if (frame !== null) {
                    return;
                }

                frame = requestAnimationFrame(function () {

                    const rect =
                        element.getBoundingClientRect();

                    if (rect.width > 0 && rect.height > 0) {

                        const x = Math.max(
                            0,
                            Math.min(
                                1,
                                (mouseX - rect.left) / rect.width
                            )
                        );

                        const y = Math.max(
                            0,
                            Math.min(
                                1,
                                (mouseY - rect.top) / rect.height
                            )
                        );

                        element.style.setProperty(
                            "--rf-x",
                            (x * 100) + "%"
                        );

                        element.style.setProperty(
                            "--rf-y",
                            (y * 100) + "%"
                        );

                        element.style.setProperty(
                            "--rf-opacity",
                            "0.20"
                        );

                        element.style.setProperty(
                            "--rf-px",
                            ((0.5 - x) * 28) + "px"
                        );

                        element.style.setProperty(
                            "--rf-py",
                            ((0.5 - y) * 18) + "px"
                        );

                    }

                    frame = null;

                });

            },
            { passive: true }
        );


        element.addEventListener(
            "pointerleave",
            function () {

                if (frame !== null) {

                    cancelAnimationFrame(frame);

                    frame = null;

                }

                element.style.setProperty(
                    "--rf-x", "50%"
                );

                element.style.setProperty(
                    "--rf-y", "50%"
                );

                element.style.setProperty(
                    "--rf-opacity", "0"
                );

                element.style.setProperty(
                    "--rf-px", "0px"
                );

                element.style.setProperty(
                    "--rf-py", "0px"
                );

            }
        );

    });

})();