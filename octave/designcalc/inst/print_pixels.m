## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn  {} {@var{px} =} print_pixels (@var{width}, @var{height}, @var{unit}, @var{dpi})
## Return @code{[width height]} in pixels that a print of the given size
## needs at @var{dpi} dots per inch.
##
## @var{unit} is @qcode{"mm"}, @qcode{"cm"}, @qcode{"in"} or @qcode{"pt"}.
## Pixels are rounded to whole numbers.  A number may also be given as a
## string with a decimal comma, such as @qcode{"29,7"}.
##
## @example
## print_pixels (21, 29.7, "cm", 300)
##   @result{} 2480   3508
## @end example
##
## The same calculation for every paper format is at
## @url{https://arteontools.com}.
## @seealso{print_size}
## @end deftypefn

function px = print_pixels (width, height, unit, dpi)
  if (nargin != 4)
    print_usage ();
  endif
  mm = dc_unit (unit);
  w = dc_number (width, "WIDTH");
  h = dc_number (height, "HEIGHT");
  d = dc_number (dpi, "DPI");
  if (! (isscalar (w) && isscalar (h) && isscalar (d)))
    error ("designcalc:number", "WIDTH, HEIGHT and DPI must be single numbers.");
  endif
  px = round ([w h] * mm / 25.4 * d);
  if (any (px < 1))
    error ("designcalc:small", "This print is smaller than one pixel.");
  endif
endfunction

%!assert (print_pixels (21, 29.7, "cm", 300), [2480 3508])
%!assert (print_pixels (210, 297, "MM", 300), [2480 3508])
%!assert (print_pixels (8.5, 11, "in", 300), [2550 3300])
%!assert (print_pixels (72, 72, "pt", 96), [96 96])
%!assert (print_pixels ("29,7", "21", " cm ", "300"), [3508 2480])
%!assert (print_pixels (85, 55, "mm", 300), [1004 650])
%!error <UNIT> print_pixels (21, 29.7, "px", 300)
%!error <UNIT> print_pixels (21, 29.7, 3, 300)
%!error <WIDTH> print_pixels (-21, 29.7, "cm", 300)
%!error <HEIGHT> print_pixels (21, "abc", "cm", 300)
%!error <DPI> print_pixels (21, 29.7, "cm", Inf)
%!error <DPI> print_pixels (21, 29.7, "cm", 2e6)
%!error <DPI> print_pixels (21, 29.7, "cm", true)
%!error <single> print_pixels ([21 10], 29.7, "cm", 300)
%!error <smaller> print_pixels (0.001, 0.001, "mm", 1)
%!error print_pixels (21, 29.7, "cm")
