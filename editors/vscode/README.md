# cobls for VS Code

Starts the [cobls](https://github.com/cobolverse/cobls) COBOL language server. See the main README for settings.

It also registers `cobrewind`, a time-travel debugger for COBOL: record a
run, then step backward, run backward to the last change of a field, and
ask `who WS-TOTAL` in the Debug Console. It needs
[cobrewind](https://github.com/cobolverse/cobrewind), cobol2rust and rustc.

And it shows COBOL code coverage from
[cobcov](https://github.com/cobolverse/cobcov) in VS Code's coverage view:
*COBOL: Run with Coverage (cobcov)*, or any lcov file.
