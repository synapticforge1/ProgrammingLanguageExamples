import tempfile
invisible = tempfile.TemporaryFile()
print(invisible.name)
#'<fdopen>'
visible = tempfile.NamedTemporaryFile()
print(visible.name)
#'/tmp/tmpZNfc_s'
visible.close()
invisible.close()