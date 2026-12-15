; Replaces the plugin's query: its inner function and class include the braces, and its
; parameters are only the name, so swapping two arguments left their types behind.
(class_declaration) @class.outer

(object_declaration) @class.outer

(class_declaration
  [
    (class_body
      .
      "{"
      _+ @class.inner
      "}")
    (enum_class_body
      .
      "{"
      _+ @class.inner
      "}")
  ])

(object_declaration
  (class_body
    .
    "{"
    _+ @class.inner
    "}"))

[
  (function_declaration)
  (getter)
  (setter)
  (secondary_constructor)
] @function.outer

(function_body
  (statements) @function.inner)

(function_body
  .
  "="
  .
  (_) @function.inner)

(secondary_constructor
  (statements) @function.inner)

(function_value_parameters
  .
  (parameter) @parameter.inner @parameter.outer
  .
  ","? @parameter.outer)

(function_value_parameters
  "," @parameter.outer
  .
  (parameter) @parameter.inner @parameter.outer)

(primary_constructor
  .
  (class_parameter) @parameter.inner @parameter.outer
  .
  ","? @parameter.outer)

(primary_constructor
  "," @parameter.outer
  .
  (class_parameter) @parameter.inner @parameter.outer)

(value_arguments
  .
  (value_argument) @parameter.inner @parameter.outer
  .
  ","? @parameter.outer)

(value_arguments
  "," @parameter.outer
  .
  (value_argument) @parameter.inner @parameter.outer)

[
  (line_comment)
  (multiline_comment)
] @comment.outer

(if_expression
  (control_structure_body) @conditional.inner) @conditional.outer

(when_expression
  (when_entry) @conditional.inner) @conditional.outer

[
  (for_statement
    (control_structure_body) @loop.inner)
  (while_statement
    (control_structure_body) @loop.inner)
] @loop.outer
