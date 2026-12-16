- [Changelog](#org87e047e)
  - [0.6.0](#org48efde1)
    - [Changed](#orgfc6b4c2)
    - [Fixed](#orgccc99b0)
    - [Documentation](#orga6fd07d)
  - [0.5.0](#orgf356dc2)
    - [Added](#org00638b4)
    - [Changed](#org2adc6a7)
    - [Fixed](#org13909e3)
    - [Documentation](#orgba25e16)


<a id="org87e047e"></a>

# Changelog


<a id="org48efde1"></a>

## 0.6.0


<a id="orgfc6b4c2"></a>

### Changed

-   The library no longer runs `bundler/setup` when loaded. Running erbtex inside another project's directory no longer picks up that project's Gemfile.
-   The `TEXINPUTS set to:` message is printed once, and only when erbtex changes `TEXINPUTS`. It is no longer changed for an input file in the current directory when `TEXINPUTS` is unset, and erbtex no longer modifies its own environment.
-   The gem now declares that it requires Ruby 3.3 or later.
-   erbtex uses [erubi](https://github.com/jeremyevans/erubi) in place of erubis, which has not been maintained since 2011. Templates produce the same output. Templates run in an object of their own and no longer see erubis's internal variables. Erubis's `{:=== ... :}` form, which printed a value to standard error, is no longer available; use `{: warn ... :}` instead. `--version` reports the erubi version.
-   `ERBTEX_PATTERN` delimiters are taken literally. Erubis had used them unescaped in a regular expression, so delimiters such as `[[ ]]` or `(( ))` failed and `.. ..` silently produced wrong output. A pattern already escaped as a regular expression, such as `\(\( \)\)`, must now be written plainly, as `(( ))`. A value that is not exactly two delimiters separated by a space is an error, and an empty value means the default `{: :}`.
-   erbtex no longer depends on or loads `fat_core`, and so no longer loads ActiveSupport. Templates that use their methods (for example `blank?`) must `require 'fat_core'` themselves. On Ruby 3.4 and later, ActiveSupport also made `bigdecimal` available under Bundler; when erbtex runs under a Gemfile, templates that `require 'bigdecimal'` need it in that Gemfile.


<a id="orgccc99b0"></a>

### Fixed

-   Output file names keep dots in the input's base name: `report.2024.tex.erb` now produces `report.2024.tex` instead of `report.tex`, and `chapter-1.2.tex` produces `chapter-1.2.etx`.
-   An input name with no matching file keeps its directory, so `erbtex sub/missing` reports `sub/missing` rather than `missing`, and an existing file named without an extension is found in its directory.
-   Extensions are also tried on names whose base contains dots: `erbtex report.2024` finds `report.2024.tex.erb`.
-   `--version` reports the version of the loaded erubis library instead of running an `erubis` executable, which might be missing from the `PATH` or belong to a different installation.
-   The `TrigTable2` example builds again. Its `DMS` helper class has a class-level `DMS.precision=` setting, correct angle arithmetic, and no longer patches `Integer`, which had broken `Integer#times`.


<a id="orga6fd07d"></a>

### Documentation

-   `--help` and the README describe the command line as erbtex parses it: only arguments starting with `\` begin the TeX commands (`&format` is passed through like other options), how the input file is chosen, and that TeX options taking a separate value belong before the file name. The README lists all of erbtex's options.
-   `--help` and the README document `ERBTEX_PATTERN` for choosing other delimiters, which was previously undocumented.


<a id="orgf356dc2"></a>

## 0.5.0


<a id="org00638b4"></a>

### Added

-   `--preprocess-only` generates the preprocessed file without invoking TeX.
-   `--no-clobber` refuses to overwrite any existing preprocessed output file.
-   Generated output starts with an identifying TeX comment.


<a id="org2adc6a7"></a>

### Changed

-   Existing output is overwritten only when its first line is the erbtex generated-file marker. Otherwise erbtex warns and exits unsuccessfully before executing the template or invoking TeX. Output from earlier versions has no marker and must be inspected before moving, deleting, or marking it for subsequent overwrites.
-   Output is rendered before writing and replaced atomically through a temporary file beside the destination. Failed rendering preserves existing output.
-   Library methods return exit status codes or raise exceptions instead of terminating the calling process. The executable handles process exits.
-   Template syntax errors and runtime backtraces identify the input filename.


<a id="org13909e3"></a>

### Fixed

-   TeX invocation preserves argument boundaries, repeated spaces, empty arguments, and literal shell characters without shell interpretation.
-   Input filenames precede trailing TeX commands, and fileless TeX invocations work.
-   `--invoke=` accepts complete executable names and paths, including spaces and hyphens, and rejects an empty executable name.
-   `--help` and `--version` match exactly and exit successfully after printing.
-   TeX failure exit codes propagate to the executable's caller.
-   Running erbtex without arguments prints usage instead of raising an error.


<a id="orgba25e16"></a>

### Documentation

-   Documented preprocessing options, overwrite protection, and handling of output generated by older versions.
-   Documented that files referenced by `\input` and `\include` are not preprocessed automatically, with a `--preprocess-only` workaround.
