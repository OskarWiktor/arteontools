## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn  {} {@var{size} =} print_size (@var{width}, @var{height}, @var{dpi})
## @deftypefnx {} {@var{size} =} print_size (@var{width}, @var{height}, @var{dpi}, @var{unit})
## Return @code{[width height]} of the print that an image of
## @var{width} x @var{height} pixels gives at @var{dpi} dots per inch.
##
## The result is in centimeters unless @var{unit} is @qcode{"mm"},
## @qcode{"in"} or @qcode{"pt"}.  It is not rounded.
##
## @example
## print_size (3000, 2000, 300)
##   @result{} 25.400   16.933
## print_size (3000, 2000, 300, "in")
##   @result{} 10.0000   6.6667
## @end example
## @seealso{print_pixels}
## @end deftypefn

function sz = print_size (width, height, dpi, unit)
  if (nargin < 3 || nargin > 4)
    print_usage ();
  endif
  if (nargin < 4)
    unit = "cm";
  endif
  mm = dc_unit (unit);
  w = dc_number (width, "WIDTH");
  h = dc_number (height, "HEIGHT");
  d = dc_number (dpi, "DPI");
  if (! (isscalar (w) && isscalar (h) && isscalar (d)))
    error ("designcalc:number", "WIDTH, HEIGHT and DPI must be single numbers.");
  endif
  sz = [w h] / d * 25.4 / mm;
endfunction

%!assert (print_size (3000, 2000, 300), [25.4 2000/300*2.54], 1e-12)
%!assert (print_size (3000, 2000, 300, "in"), [10 2000/300], 1e-12)
%!assert (print_size (2480, 3508, 300, "mm"), [2480 3508] / 300 * 25.4, 1e-12)
%!assert (print_size (96, 96, 96, "pt"), [72 72], 1e-12)
%!assert (print_size ("3000", "2000,5", 300), [25.4 2000.5/300*2.54], 1e-12)
%!error <UNIT> print_size (3000, 2000, 300, "px")
%!error <DPI> print_size (3000, 2000, 0)
%!error <WIDTH> print_size ([], 2000, 300)
%!error print_size (3000, 2000)
