# Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
import sys
from dataclasses import dataclass
from typing import List, Dict, Any

@dataclass
class Configuration:
    map: Dict[str, Any]
    
    @property
    def full_name(self) -> str:
        return self.map['Full Name']
    
    @property
    def favorite_fruit(self) -> str:
        return self.map['Favorite Fruit']
    
    @property
    def needs_peeling(self) -> bool:
        return self.map['Needs Peeling']
    
    @property
    def other_family(self) -> List[str]:
        return self.map['Other Family']
    
    @property
    def cwd(self) -> str:
        return self.map['cwd']

def main(args: List[str]) -> None:
    cwd = os.path.dirname(os.path.abspath(__file__))
    config_path = args[0] if len(args) > 0 else os.path.join(cwd + "/rsc/rosetta.conf")
    
    try:
        with open(config_path, 'r', encoding='utf-8') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"Error: Configuration file not found: {config_path}")
        return

    key_value_pairs = [
        to_key_value_pair(line.strip())
        for line in lines
        if line.strip() and not commented_out(line.strip())
    ]

    configuration_map = {"Needs Peeling": True}
    for key, value in key_value_pairs:
        if key == "FULLNAME":
            configuration_map["Full Name"] = value
        elif key == "FAVOURITEFRUIT":
            configuration_map["Favorite Fruit"] = value
        elif key == "NEEDSPEELING":
            configuration_map["Needs Peeling"] = value
        elif key == "SEEDSREMOVED":
            configuration_map["Seeds Removed"] = value
        elif key == "OTHERFAMILY":
            configuration_map["Other Family"] = [item.strip() for item in value.split(",")]
        else:
            print(f"Encountered unexpected key {key}={value}")

    configuration = Configuration(configuration_map)
    for key, value in configuration.map.items():
        print(f"{key}:")
        print(value)
        print()

def commented_out(line: str) -> bool:
    return line.startswith("#") or line.startswith(";")

def to_key_value_pair(line: str) -> tuple:
    parts = line.split(" ", 1)
    return (parts[0], parts[1] if len(parts) > 1 else "")

if __name__ == "__main__":
    main(sys.argv[1:])

