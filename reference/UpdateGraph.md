# extract or alter graph parameters

This has been deprecated. Either grabs the specified label or sets it to
a newly specified value. In this case the graph is re-drawn and the
graph object is updated.

## Usage

``` r
UpdateGraph(object, ...)

Main(graph, label = NULL)

XLab(graph, label = NULL)

YLab(graph, label = NULL)
```

## Arguments

- graph, object:

  The graph object to be updated.

- label:

  the text to be used in place of the current text label. Use of the
  default NULL leads to the extraction of the current value and no
  updating is done.

- ...:

  the set of parameters to be altered.

## Value

The graph object will be updated in the global environment if a new
value is assigned.

## Details

Specify the label to be an empty text string if the desire is to delete
the current label.

## Author

A. Jonathan R. Godfrey
