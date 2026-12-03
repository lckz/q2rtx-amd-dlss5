#!/usr/bin/env python3
"""Patch an AQ2:TNG-family game source (TNG, spaq2-pe) to Q2RTX Overdrive's game ABI:
entity_state_t gains oldEffects (after effects) and scale/alpha (after event); game_export_t
gains GetWaterLevel before ServerCommand; g_main.c exports it. Idempotent. Usage: patch.py <source dir>"""
import re, sys, os
src = sys.argv[1]
def rd(p): return open(os.path.join(src, p), encoding='latin-1').read()
def wr(p, s): open(os.path.join(src, p), 'w', encoding='latin-1').write(s)

s = rd('q_shared.h')
if 'oldEffects' not in s:
    i = s.index('typedef struct entity_state_s'); j = s.index('entity_state_t;', i)
    b = s[i:j]
    b, n1 = re.subn(r'(unsigned int\s+effects;[^\n]*\n)', r'\1  unsigned int oldEffects;\t// Q2RTX Overdrive ABI: engine-side field, left 0\n', b, count=1)
    b, n2 = re.subn(r'(\bint\s+event;[^\n]*\n)', r'\1  float scale;\t\t\t// Q2RTX Overdrive ABI: 0 = unscaled\n  float alpha;\t\t\t// Q2RTX Overdrive ABI: 0 = opaque\n', b, count=1)
    assert n1 == 1 and n2 == 1, 'entity_state_t fields not found'
    wr('q_shared.h', s[:i] + b + s[j:])

s = rd('game.h')
if 'GetWaterLevel' not in s:
    k = s.index('game_export_t;'); i = s.rindex('typedef struct', 0, k)
    b = s[i:k]
    m = re.search(r'\n(\s*)void\s*\(\*ServerCommand\)\s*\(\s*void\s*\)\s*;', b)
    assert m, 'ServerCommand not found'
    b = b[:m.start()] + f'\n{m.group(1)}// Q2RTX Overdrive ABI: the first player\'s water level\n{m.group(1)}int (*GetWaterLevel)(void);' + b[m.start():]
    wr('game.h', s[:i] + b + s[k:])

s = rd('g_main.c')
if 'Q2RTX_GetWaterLevel' not in s:
    a = 'globals.ServerCommand = ServerCommand;'
    assert s.count(a) == 1, 'globals.ServerCommand assignment not found'
    s = s.replace(a, a + '\n\tglobals.GetWaterLevel = Q2RTX_GetWaterLevel;')
    k = s.index('game_export_t *GetGameAPI')
    s = s[:k] + '''/* Q2RTX Overdrive ABI: game_export_t's GetWaterLevel, the first in-use player's water level
   (0-3), as the engine's own baseq2 GetPlayerWaterLevel. */
static int Q2RTX_GetWaterLevel(void)
{
\tint i;
\tfor (i = 0; i < game.maxclients; i++) {
\t\tedict_t *ent = g_edicts + 1 + i;
\t\tif (ent->inuse && ent->client)
\t\t\treturn ent->waterlevel;
\t}
\treturn 0;
}

''' + s[k:]
    wr('g_main.c', s)
print('patched', src)
