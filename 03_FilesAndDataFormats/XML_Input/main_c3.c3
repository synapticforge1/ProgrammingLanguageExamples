// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_c.c (Rosetta Code has no C3 solution); the C3 standard library has no XML parser, so a small hand-written scanner prints the Name of every Student element. Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

const String XML_TEXT = `<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
`;

fn bool is_space(char c) => c == ' ' || c == '\t' || c == '\n' || c == '\r';

fn bool is_name_char(char c)
{
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == ':' || c == '-' || c == '.';
}

// Print an attribute value, decoding the XML entities and character references.
fn void print_value(String s)
{
	DString out;
	out.tinit();
	usz i = 0;
	while (i < s.len)
	{
		if (s[i] == '&')
		{
			usz semi = i + 1;
			while (semi < s.len && s[semi] != ';') semi++;
			if (semi < s.len)
			{
				String r = s[i + 1..semi - 1];
				if (r.len > 1 && r[0] == '#')
				{
					uint cp = 0;
					if (r[1] == 'x')
					{
						foreach (c : r[2..])
						{
							uint d = c <= '9' ? (uint)(c - '0') : (uint)((c | 32) - 'a' + 10);
							cp = cp * 16 + d;
						}
					}
					else
					{
						foreach (c : r[1..]) cp = cp * 10 + (uint)(c - '0');
					}
					out.append_char32(cp);
				}
				else if (r == "amp") { out.append_char('&'); }
				else if (r == "lt") { out.append_char('<'); }
				else if (r == "gt") { out.append_char('>'); }
				else if (r == "quot") { out.append_char('"'); }
				else if (r == "apos") { out.append_char('\''); }
				i = semi + 1;
				continue;
			}
		}
		out.append_char(s[i]);
		i++;
	}
	io::printn(out.str_view());
}

fn void print_names(String xml)
{
	usz p = 0;
	while (p < xml.len)
	{
		if (xml[p] != '<')
		{
			p++;
			continue;
		}
		p++;
		if (p >= xml.len || xml[p] == '/' || xml[p] == '!' || xml[p] == '?') continue;
		usz ns = p;
		while (p < xml.len && is_name_char(xml[p])) p++;
		bool is_student = xml[ns..p - 1] == "Student";
		while (p < xml.len && xml[p] != '>')
		{
			while (p < xml.len && (is_space(xml[p]) || xml[p] == '/')) p++;
			if (p >= xml.len || xml[p] == '>') break;
			usz an = p;
			while (p < xml.len && xml[p] != '=' && !is_space(xml[p]) && xml[p] != '>') p++;
			String attr = xml[an..p - 1];
			while (p < xml.len && is_space(xml[p])) p++;
			if (p >= xml.len || xml[p] != '=') continue;
			p++;
			while (p < xml.len && is_space(xml[p])) p++;
			char quote = xml[p];
			p++;
			usz vs = p;
			while (p < xml.len && xml[p] != quote) p++;
			String value = vs < p ? xml[vs..p - 1] : "";
			if (p < xml.len) p++;
			if (is_student && attr == "Name") print_value(value);
		}
	}
}

fn int main(String[] args)
{
	print_names(XML_TEXT);
	return 0;
}
