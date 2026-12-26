## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn  {} {@var{rem} =} px2rem (@var{px})
## @deftypefnx {} {@var{rem} =} px2rem (@var{px}, @var{base})
## Convert pixels to rem.  @var{base} is the root font size in pixels and
## is 16 when you leave it out, which is the default in browsers.
## @var{px} can be an array.
##
## @example
## px2rem ([12 18 24])
##   @result{} 0.7500   1.1250   1.5000
## @end example
##
## A converter with a table of common sizes is at
## @url{https://arteontools.com}.
## @end deftypefn

function rem = px2rem (px, base)
  if (nargin < 1 || nargin > 2)
    print_usage ();
  endif
  if (nargin < 2)
    base = 16;
  endif
  b = dc_number (base, "BASE");
  if (! isscalar (b))
    error ("designcalc:number", "BASE must be a single number.");
  endif
  rem = dc_number (px, "PX") / b;
endfunction

%!assert (px2rem (16), 1)
%!assert (px2rem (18), 1.125)
%!assert (px2rem ([12 18 24]), [0.75 1.125 1.5])
%!assert (px2rem (15, 10), 1.5)
%!assert (px2rem ("18,5", "16"), 18.5 / 16)
%!error <PX> px2rem (0)
%!error <PX> px2rem ([16 NaN])
%!error <PX> px2rem ("16px")
%!error <BASE> px2rem (16, [10 20])
%!error <BASE> px2rem (16, -1)
%!error px2rem ()
