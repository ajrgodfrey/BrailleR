# Create a standard boxplot with a few extra elements added to the output object

This function is deprecated. This function is a wrapper to the standard
`boxplot()` function in the graphics package. It adds detail to the
stored object so that a better text description can be formulated using
the [`VI()`](http://ajrgodfrey.github.io/BrailleR/reference/VI.md)
method in the BrailleR package.

## Usage

``` r
boxplot(x, ...)
```

## Arguments

- x:

  a numeric variable.

- ...:

  additional arguments passed on to the plotting function.

## Value

An object of class boxplot. This class is just a placeholder for the
contents of the object used to create a boxplot which would otherwise
not be stored in a usable format. The class is not intended for the
user; it is a tool that enables the BrailleR package to deliver a
readable text version of the plot.

## Details

This function masks the function of the same name in the graphics
package. The base R implementation does create an object, but does not
give it a class attribute, the object does not store all graphical
arguments that are passed to the `boxplot()` function. The functionality
should be no different at all for anyone who is not using the
[`VI()`](http://ajrgodfrey.github.io/BrailleR/reference/VI.md) function
to gain a more detailed text description of the boxplot. See the help
page for the
[`graphics::boxplot()`](https://rdrr.io/r/graphics/boxplot.html)
function to get a more complete description of boxplot creation.

## Note

I would love to see this function become redundant. This will happen if
the extra functionality is included in the `boxplot()` function in the
graphics package. This should be possible as the user experience will
not be any different, no matter if the user is blind or sighted.

## References

The problem of not including class attributes for graphs was identified
in: Godfrey, A.J.R. (2013) ‘Statistical Software from a Blind Person's
Perspective: R is the Best, but we can make it better’, The R Journal
5(1), pp73-79.

## See also

The base R implementation of the
[`boxplot`](https://rdrr.io/r/graphics/boxplot.html) function should be
consulted; see the entry in the
[graphics](https://rdrr.io/r/graphics/graphics-package.html) package

## Author

A. Jonathan R. Godfrey
