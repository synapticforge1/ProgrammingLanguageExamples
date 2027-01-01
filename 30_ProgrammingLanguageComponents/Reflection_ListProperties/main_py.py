# Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Python lists its properties at run time: the class attributes and the instance attributes.
# Changed (D102): the list is sorted by name (a leading underscore does not count), as in the other languages.
from dataclasses import dataclass, field
from typing import Any

class BaseExample:
    def __init__(self, base_prop: str):
        self.base_prop = base_prop
        self._protected_prop = "inherited protected value"

@dataclass
class Example(BaseExample):
    prop1: str
    prop2: int
    base_prop: str
    _private_prop: str = field(default="private value", init=False)
    
    def __post_init__(self):
        super().__init__(self.base_prop)
    
    @property
    def prop3(self) -> str:
        return "property without backing field"
    
    @property
    def prop4(self) -> str:
        if not hasattr(self, '_prop4'):
            self._prop4 = "delegated value"
        return self._prop4

if __name__ == "__main__":
    example = Example(prop1="abc", prop2=1, base_prop="inherited public value")
    props = {**vars(Example), **vars(example)}
    
    for name, value in sorted(props.items(), key=lambda item: item[0].lstrip('_')):
        if not name.startswith('__'):
            if isinstance(value, property):
                print(f"{name:<13} -> {value.fget(example)}")
            elif not callable(value):
                print(f"{name:<13} -> {getattr(example, name)}")