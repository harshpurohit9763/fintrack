"""Lists every text that can be translated, in the order it stands in the code.

python tool/lang_keys.py            prints them with their numbers
"""
import re, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEXT = r"'((?:[^'\\]|\\.)*)'"


def plain(s):
    return s.replace("\\'", "'").replace('\\n', '\n').replace('\\$', '$').replace('\\\\', '\\')


def keys():
    words = (ROOT / 'lib/core/constants/app_strings.dart').read_text(encoding='utf8')
    seed = (ROOT / 'lib/data/seed.dart').read_text(encoding='utf8')
    found = re.findall(r'_t\(\s*' + TEXT, words) + re.findall(r"_c\(" + TEXT, seed)
    return list(dict.fromkeys(plain(s) for s in found))


if __name__ == '__main__':
    for i, k in enumerate(keys()):
        print(i, k.replace('\n', '\\n'))
