# Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# Mojo 1.2 has no XML library (D79): Python's xml.etree.ElementTree parses the XML through interop.
from std.python import Python


def main() raises:
    var xml = """
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
"""
    var et = Python.import_module("xml.etree.ElementTree")
    var root = et.fromstring(xml)
    for student in root.findall("Student"):
        var name = student.get("Name")
        if name is not None:
            print(String(name))
