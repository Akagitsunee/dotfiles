; extends

; The plugin's inner class includes the braces; the smaller match wins.
(class_body
  .
  "{"
  _+ @class.inner
  "}")
