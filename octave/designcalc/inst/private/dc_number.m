## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn {} {@var{x} =} dc_number (@var{value}, @var{name})
## Read a real number above 0 and up to 1000000.  A string such as "29,7"
## with a decimal comma is accepted.  Arrays are allowed.  Private helper.
## @end deftypefn

function x = dc_number (value, name)
  if (ischar (value) && isrow (value))
    x = str2double (strrep (strtrim (value), ",", "."));
  elseif ((isnumeric (value) || islogical (value)) && isreal (value) && ! isempty (value))
    x = double (value);
  else
    x = NaN;
  endif
  if (islogical (value) || any (! isfinite (x(:))) || any (x(:) <= 0) || any (x(:) > 1e6))
    error ("designcalc:number",
           "%s must be a number above 0 and up to 1000000.", name);
  endif
endfunction
