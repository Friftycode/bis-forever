# Raid BiS picks from guides published after the raids opened (9 Dec 2026), read 15 Dec 2026.
# Only raid-sourced picks are listed; pre-raid, crafted and reputation picks stay with the stat scoring.
# spec = { item id: [domains] }
WH, CC, IV = "wowhead", "conquestcapped", "icy-veins"
_MAGE = {280455: [WH, CC], 280454: [WH, CC], 278539: [WH, CC], 280450: [WH, CC], 280451: [WH], 280452: [WH, CC],
         278395: [WH], 278304: [WH, CC], 17067: [WH, CC], 278226: [WH, CC], 278495: [WH]}
_DEMO = {280887: [CC], 280882: [CC], 278539: [CC], 280883: [CC], 279047: [CC], 278659: [CC], 278463: [CC],
         278304: [CC], 17067: [CC], 278226: [CC]}
GUIDE = {
    "MAGE_ARCANE": {**_MAGE, 278210: [WH, CC], 278389: [WH, CC]},
    "MAGE_FIRE": {**_MAGE, 279047: [WH, CC], 278389: [WH, CC]},
    "MAGE_FROST": {**_MAGE, 278928: [CC], 278659: [WH], 278389: [CC], 280453: [WH]},
    "WARLOCK_AFF": {279484: [WH], 278495: [WH], 280882: [WH], 278539: [WH], 280888: [WH], 279495: [WH], 278463: [WH],
                    278395: [WH], 17067: [WH], 278226: [WH]},
    "WARLOCK_DEMO_S": _DEMO,
    "WARLOCK_DEMO_F": _DEMO,
    "WARLOCK_DESTRO": {280887: [CC], 280882: [CC], 278539: [CC], 280883: [CC], 279047: [CC], 278389: [CC], 280889: [CC],
                       17067: [CC], 278226: [CC]},
    "PRIEST_HOLY": {280918: [IV, CC], 280917: [IV, CC], 278420: [IV, CC], 278505: [IV], 278434: [CC], 278508: [IV, CC],
                    278272: [IV, CC], 280915: [IV], 280914: [IV, CC], 278498: [IV], 278519: [CC], 278551: [IV, CC],
                    278405: [IV, CC], 278305: [IV, CC]},
    "PRIEST_DISC": {280918: [CC], 280917: [CC], 280912: [CC], 278434: [CC], 278508: [CC], 278272: [CC], 280914: [CC],
                    278519: [CC], 280213: [CC], 278551: [CC], 278405: [CC], 278305: [CC]},
    "PRIEST_SHADOW": {280924: [WH], 278495: [WH], 278441: [WH], 278539: [WH], 280919: [WH], 279495: [WH], 278463: [WH],
                      278226: [WH], 228166: [WH]},
    "DRUID_BAL": {278495: [WH], 278607: [WH], 278539: [WH], 278542: [WH], 281003: [WH], 278414: [WH], 281002: [WH],
                  278395: [WH], 17067: [WH]},
    "DRUID_RESTO": {280976: [WH, CC], 278317: [WH, CC], 280974: [WH, CC], 278272: [WH, CC], 280971: [WH], 280977: [WH],
                    278505: [WH], 278434: [CC], 280965: [WH], 278947: [CC], 278522: [WH], 280967: [CC],
                    278498: [WH], 278519: [CC], 280213: [CC], 278664: [CC]},
    "SHAMAN_ELE": {280963: [WH], 278959: [WH], 278539: [WH], 278542: [WH], 280958: [WH], 278320: [WH], 278301: [WH],
                   278495: [WH], 278395: [WH], 278304: [WH], 278658: [WH]},
    "SHAMAN_RESTO": {278263: [CC], 278422: [CC], 278947: [CC], 278272: [CC], 278414: [CC], 279492: [CC], 280213: [CC],
                     278519: [CC], 278664: [CC]},
    "PALADIN_HOLY": {278453: [WH], 280935: [WH], 280934: [WH], 278321: [WH], 278272: [WH], 280933: [WH], 280932: [WH],
                     280213: [WH], 278551: [WH]},
}
