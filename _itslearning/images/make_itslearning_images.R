# Makes the itslearning images: one course card and one per plan.
# Run from the project folder: Rscript _itslearning/images/make_itslearning_images.R
#
# itslearning shows these as small thumbnails (about 180 px wide), so they are
# stylised icons: no small text, bold shapes and thick lines. Everything sits in
# the central area (x 3.5 to 12.5 of 16) so the thumbnail crop never cuts it.

out <- "_itslearning/images"
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# Book palette (custom.scss and the cover plot)
bg    <- "#E6F1FB"
dark  <- "#0C447C"
mid   <- "#185FA5"
light <- "#378ADD"
pale  <- "#B5D4F4"
faint <- "#D3E4F6"
white <- "#FFFFFF"
mono  <- "mono"

morph <- read.csv("data/morphometry.csv")
morph$Height <- morph$Height / 10
morph$HandLength <- morph$HandLength / 10

# Opens a 1600 x 900 PNG with an empty canvas, 0 to 16 across and 0 to 9 up
canvas <- function(name) {
  png(file.path(out, paste0(name, ".png")), width = 1600, height = 900,
      res = 200, type = "cairo", bg = bg)
  par(mar = c(0, 0, 0, 0), bg = bg)
  plot.new()
  plot.window(xlim = c(0, 16), ylim = c(0, 9), xaxs = "i", yaxs = "i", asp = 1)
}

# Rounded rectangle
rrect <- function(x0, y0, x1, y1, r = 0.3, col = white, border = dark,
                  lwd = 8) {
  t <- seq(0, pi / 2, length.out = 20)
  xs <- c(x1 - r + r * cos(t), x0 + r - r * sin(t),
          x0 + r - r * cos(t), x1 - r + r * sin(t))
  ys <- c(y1 - r + r * sin(t), y1 - r + r * cos(t),
          y0 + r - r * sin(t), y0 + r - r * cos(t))
  polygon(xs, ys, col = col, border = border, lwd = lwd, ljoin = "round")
}

# Rescales x and y into a box on the canvas
fit_to <- function(v, lo, hi) lo + (v - min(v)) / diff(range(v)) * (hi - lo)

# A fixed, evenly spread subset of the data, so the dots stay readable
set.seed(1)
sub <- morph[sample(nrow(morph), 28), ]

# 00 Course card: bold scatter and fitted line
canvas("00_course_card")
sx <- fit_to(sub$HandLength, 4.7, 12)
sy <- fit_to(sub$Height, 1.7, 7.4)
fit <- lm(sy ~ sx)
segments(4, 1, 4, 8, col = pale, lwd = 8, lend = "round")
segments(4, 1, 12.4, 1, col = pale, lwd = 8, lend = "round")
points(sx, sy, pch = 21, bg = light, col = bg, cex = 3.6, lwd = 3)
clip(4, 12.4, 1, 8)
abline(fit, col = dark, lwd = 14)
dev.off()

# 01 Start here: a route of seven steps ending in a tick
canvas("01_start_here")
xs <- seq(3.6, 11, length.out = 7)
segments(xs[1], 4.5, 12.4, 4.5, col = pale, lwd = 26, lend = "round")
points(xs, rep(4.5, 7), pch = 21, bg = mid, col = bg, cex = 6.6, lwd = 5)
symbols(12.4, 4.5, circles = 0.95, inches = FALSE, add = TRUE, bg = dark,
        fg = bg, lwd = 4)
lines(c(12.0, 12.28, 12.82), c(4.52, 4.2, 4.85), col = white, lwd = 9,
      lend = "round", ljoin = "round")
dev.off()

# 02 Getting set up: an RStudio-style window with four panes
canvas("02_getting_set_up")
rrect(4, 1.2, 12, 7.8, r = 0.4, col = white, lwd = 10)
segments(8, 1.2, 8, 7.8, col = dark, lwd = 8)
segments(4, 4.5, 12, 4.5, col = dark, lwd = 8)
rect(8.15, 1.35, 11.85, 4.35, col = faint, border = NA)
rect(8.15, 4.65, 11.85, 7.65, col = faint, border = NA)
# script lines in the top-left pane
segments(4.6, c(6.9, 6.2, 5.5), c(7.2, 6.6, 7.0), c(6.9, 6.2, 5.5),
         col = light, lwd = 12, lend = "round")
# console prompt in the bottom-left pane
text(4.6, 2.85, ">", adj = c(0, 0.5), col = mid, font = 2, cex = 4, family = mono)
segments(5.6, 2.85, 6.6, 2.85, col = pale, lwd = 12, lend = "round")
dev.off()

# 03 R basics: the assignment arrow
canvas("03_r_basics")
rrect(3.4, 2, 12.6, 7, r = 0.5, col = white, border = pale, lwd = 6)
text(8, 4.5, "x <- 5", col = dark, font = 2, cex = 5.2, family = mono)
dev.off()

# 04 Importing and checking data: a file flowing into a table
canvas("04_importing_data")
polygon(c(3.6, 5.8, 6.8, 6.8, 3.6), c(7.4, 7.4, 6.4, 1.6, 1.6),
        col = white, border = dark, lwd = 9, ljoin = "round")
polygon(c(5.8, 5.8, 6.8), c(7.4, 6.4, 6.4), col = pale, border = dark,
        lwd = 7, ljoin = "round")
text(5.2, 3.2, "csv", col = mid, font = 2, cex = 3.6)
arrows(7.4, 4.5, 8.7, 4.5, col = mid, lwd = 12, length = 0.18, angle = 35)
gx <- seq(9.2, 12.4, length.out = 4); gy <- seq(7.0, 2.0, length.out = 6)
rect(gx[1], gy[2], gx[4], gy[1], col = mid, border = NA)
rect(gx[1], gy[6], gx[4], gy[2], col = white, border = NA)
segments(gx, gy[6], gx, gy[1], col = dark, lwd = 5)
segments(gx[1], gy, gx[4], gy, col = dark, lwd = 5)
dev.off()

# 05 Just enough data handling: a table with one column changed and rows picked
canvas("05_data_handling")
gx <- seq(4.5, 11.5, length.out = 4); gy <- seq(7.6, 1.4, length.out = 8)
rect(gx[1], gy[2], gx[4], gy[1], col = mid, border = NA)
keep <- c(TRUE, FALSE, TRUE, FALSE, TRUE, TRUE)
for (i in 1:6) {
  rect(gx[1], gy[i + 2], gx[4], gy[i + 1],
       col = if (keep[i]) white else faint, border = NA)
  if (keep[i]) rect(gx[2], gy[i + 2], gx[3], gy[i + 1], col = pale,
                    border = NA)
}
rect(gx[2], gy[2], gx[3], gy[1], col = light, border = NA)
segments(gx, gy[8], gx, gy[1], col = dark, lwd = 5)
segments(gx[1], gy, gx[4], gy, col = dark, lwd = 5)
dev.off()

# 06 Simple plots: histogram, box plot and scatter plot as three icons
canvas("06_simple_plots")
base <- 2
# histogram
hx <- seq(3.4, 6.0, length.out = 7)
hh <- c(1.2, 2.8, 4.6, 3.8, 4.2, 2.2)
rect(hx[-7], base, hx[-1], base + hh, col = light, border = bg, lwd = 4)
# box plot
segments(8, base + 0.4, 8, base + 4.6, col = dark, lwd = 8)
rect(7.3, base + 1.5, 8.7, base + 3.4, col = pale, border = dark, lwd = 8)
segments(7.3, base + 2.4, 8.7, base + 2.4, col = dark, lwd = 10)
# scatter
px <- c(10.1, 10.5, 10.9, 11.2, 11.6, 11.9, 12.3, 12.6)
py <- base + c(0.6, 1.4, 1.0, 2.2, 2.6, 2.0, 3.6, 4.0)
points(px, py, pch = 21, bg = light, col = bg, cex = 3.2, lwd = 3)
segments(3.2, base, 12.8, base, col = dark, lwd = 8, lend = "round")
dev.off()

# 07 The t-test: two groups compared, with their means
canvas("07_t_test")
segments(c(6, 10), c(1.6, 3.2), c(6, 10), c(5.2, 7.6), col = dark, lwd = 8)
rect(5, 2.6, 7, 4.3, col = pale, border = dark, lwd = 8)
rect(9, 4.4, 11, 6.4, col = pale, border = dark, lwd = 8)
segments(c(5, 9), c(3.4, 5.4), c(7, 11), c(3.4, 5.4), col = dark, lwd = 10)
segments(6, 3.4, 10, 5.4, col = mid, lwd = 7, lty = "22")
points(c(6, 10), c(3.4, 5.4), pch = 23, bg = light, col = dark, cex = 4,
       lwd = 4)
dev.off()

# 08 Simple regression: a fitted line and the gaps to the points
canvas("08_simple_regression")
rx <- c(4.2, 5.2, 6.1, 7.0, 7.9, 8.9, 9.8, 10.8, 11.7)
ry <- c(2.6, 1.9, 3.6, 3.0, 4.8, 4.2, 6.1, 5.4, 6.7)
rf <- lm(ry ~ rx)
segments(rx, ry, rx, fitted(rf), col = light, lwd = 7, lend = "round")
clip(3.6, 12.4, 0.5, 8.5)
abline(rf, col = dark, lwd = 14)
points(rx, ry, pch = 21, bg = light, col = bg, cex = 3.8, lwd = 3)
dev.off()

# 09 Final quiz: a large tick
canvas("09_final_quiz")
symbols(8, 4.5, circles = 3, inches = FALSE, add = TRUE, bg = mid, fg = bg,
        lwd = 4)
lines(c(6.6, 7.6, 9.6), c(4.5, 3.4, 5.9), col = white, lwd = 26,
      lend = "round", ljoin = "round")
dev.off()

# 10 Glossary: a normal curve with mean and 95% interval
canvas("10_glossary")
xx <- seq(-3.2, 3.2, length.out = 400)
cx <- function(z) 8 + z * 1.35
cy <- function(d) 1.5 + d * 14.5
inside <- abs(xx) <= 1.96
polygon(cx(c(-1.96, xx[inside], 1.96)), cy(c(0, dnorm(xx[inside]), 0)),
        col = pale, border = NA)
lines(cx(xx), cy(dnorm(xx)), col = dark, lwd = 12)
segments(cx(0), cy(0), cx(0), cy(dnorm(0)), col = mid, lwd = 8)
segments(cx(-3.2), cy(0), cx(3.2), cy(0), col = dark, lwd = 8, lend = "round")
dev.off()

cat("Done:", length(list.files(out, pattern = "png$")), "images in", out, "\n")
