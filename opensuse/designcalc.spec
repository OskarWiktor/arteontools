#
# spec file for package designcalc
#
# Copyright (c) 2026 ArteonTools
#
# All modifications and additions to the file contributed by third parties
# remain the property of their copyright owners, unless otherwise agreed
# upon. The license for this file, and modifications and additions to the
# file, is the same license as for the pristine package itself.
#

Name:           designcalc
Version:        1.0.1
Release:        0
Summary:        Color contrast, print sizes in pixels and rem units on the command line
License:        MIT
URL:            https://arteontools.com
Source0:        %{name}-%{version}.tar.gz
BuildRequires:  cargo
BuildRequires:  rust

%description
designcalc answers three questions that come up when you design for screen and
print. It checks whether text is readable on its background with the WCAG 2.2
contrast ratio, converts paper sizes, millimeters, centimeters and inches to
pixels at any DPI, and converts pixels to rem units and back.

%prep
%autosetup

%build
cargo build --release --offline --locked

%check
cargo test --release --offline --locked

%install
install -Dm0755 target/release/%{name} %{buildroot}%{_bindir}/%{name}
install -Dm0644 %{name}.1 %{buildroot}%{_mandir}/man1/%{name}.1

%files
%license LICENSE
%doc README.md
%{_bindir}/%{name}
%{_mandir}/man1/%{name}.1%{?ext_man}

%changelog
