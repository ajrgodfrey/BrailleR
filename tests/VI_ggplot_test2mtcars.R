
library(BrailleR)
library(ggplot2)


# Add some factor variables to mtcars
m <- within(mtcars, {
  am <- as.factor(ifelse(am, "auto", "manual"))
  cyl <- as.factor(cyl)
})

# Plot - exercise the various plot parameters and geoms
# points, smoothing, log-transform, xlim
VI(
  ggplot(m, aes(x = disp, y = mpg)) +
    geom_point() +
    geom_smooth() +
    facet_grid(. ~ am, margins = TRUE) +
    labs(
      title = "Cars, cars, cars",
      x = "displacement",
      y = "Miles per gallon"
    ) +
    scale_y_log10() +
    scale_x_continuous(limits = c(90, 450))
)

# Boxplot, title, subtitle and caption
VI(
  ggplot(m, aes(x = cyl, y = mpg)) +
    geom_boxplot() +
    labs(
      title = "MPG by cyl",
      subtitle = "for mtcars dataset",
      caption = "some caption here"
    )
)

# Line, no annotation
VI(
  ggplot(economics[1:8, ], aes(x = date, y = unemploy)) +
    geom_line()
)

# Add a horizontal line
VI(
  ggplot(economics[1:20, ], aes(x = date, y = unemploy)) +
    geom_line() +
    geom_hline(yintercept = 3000, colour = "blue")
)




# Set some constant aesthetics
VI(
  ggplot(m, aes(x = disp, y = mpg)) +
    geom_point(
      shape = "x",
      size = 5,
      alpha = 0.3
    )
)

# With some variable aesthetics
VI(
  ggplot(m[1:10, ], aes(x = disp, y = mpg, shape = am, size = hp)) +
    geom_point()
)

# Categorical axis with not all categories in all facets
VI(
  ggplot(m, aes(x = cyl, y = mpg)) +
    geom_point() +
    facet_grid(
      . ~ round(disp / 100),
      scales = "free"
    )
)

# Faceted histogram
VI(
  ggplot(m, aes(x = mpg)) +
    geom_histogram() +
    facet_wrap(~ cyl)
)






# Test all aesthetics for all supported plot types
# Note: These charts don't necessarily make sense, and some look disgusting.
# They're just to test printing all the aesthetic information.

### Points
VI(
  ggplot(
    m[1:10, ],
    aes(
      x = mpg,
      y = disp,
      alpha = am,
      colour = mpg,
      fill = mpg,
      size = disp
    )
  ) +
    geom_point(shape = 20)
)

### Histogram
VI(
  ggplot(
    m[1:10, ],
    aes(
      x = mpg,
      alpha = am,
      colour = am,
      fill = am,
      linetype = am,
      linewidth = as.numeric(am)
    )
  ) +
    geom_histogram(bins = 5)
)


### Boxplots
VI(
  ggplot(
    m,
    aes(
      x = cyl,
      y = mpg,
      alpha = am,
      colour = am,
      fill = am,
      linetype = am,
      linewidth = as.numeric(am)
    )
  ) +
    geom_boxplot()
)



### Line
VI(
  ggplot(
    m[1:10, ],
    aes(
      x = disp,
      y = mpg,
      alpha = am,
      colour = am,
      linetype = am,
      linewidth = as.numeric(am)
    )
  ) +
    geom_line()
)


# Test graph types when number of items exceeds threshold,
# so no detail is printed

VI(
  ggplot(m, aes(x = mpg, y = disp)) +
    geom_point()
)

VI(
  ggplot(m, aes(x = mpg, y = disp)) +
    geom_line()
)

VI(
  ggplot(m, aes(x = as.factor(mpg), y = disp)) +
    geom_boxplot()
)

VI(
  ggplot(m, aes(x = mpg)) +
    geom_histogram()
)

# ---

VI(
  ggplot(m, aes(x = mpg, y = disp)) +
    geom_smooth()
)

