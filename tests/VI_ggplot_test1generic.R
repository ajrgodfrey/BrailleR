
library(BrailleR)
library(ggplot2)


# Test cases for different methods of providing data

x <- 1:10
y <- c(2, 5, 1, 4, 3, 5, 1, 3, 2, 4)
z <- as.factor(rep(c("yes", "no"), 5))

df <- data.frame(x, y, z)

# Data frame provided to data parameter
VI(
  ggplot(df, aes(x = x, y = y)) +
    geom_point() +
    facet_grid(. ~ z)
)

# Data frame provided to data parameter, function evaluation
VI(
  ggplot(df, aes(x = x * 2, y = 10 - y)) +
    geom_point() +
    facet_grid(. ~ z)
)

# No data parameter, data frame accessed directly
# Doesn't seem to be possible to facet this way
VI(
  ggplot() +
    geom_point(aes(x = df$x, y = df$y))
)

# No data parameter, data frame accessed directly, function evaluation
VI(
  ggplot() +
    geom_point(aes(x = df$x * 2, y = 10 - df$y))
)

# Separate vectors accessed directly
VI(
  ggplot() +
    geom_point(aes(x = x, y = y))
)

# Separate vectors accessed directly, function evaluation
VI(
  ggplot() +
    geom_point(aes(x = x * 2, y = 10 - y))
)

# Constants
VI(
  ggplot() +
    geom_point(
      aes(
        x = 1:10,
        y = c(2, 5, 1, 4, 3, 5, 1, 3, 2, 4)
      )
    )
)


