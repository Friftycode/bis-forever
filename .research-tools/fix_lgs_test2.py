import sys
p = sys.argv[1]
s = open(p, "rb").read().decode("utf-8")
nl = "\r\n" if "\r\n" in s else "\n"
a = "\tlocal row = page.loot.rows[1]" + nl + "\tlocal id = row.data.id" + nl
assert s.count(a) == 1, s.count(a)
pre = ("\t-- The first row may already be on the list from earlier steps: start from it off the list" + nl +
       "\tif page.wished(page.loot.rows[1].data.id) then page.loot.rows[1].wish:GetScript(\"OnClick\")(page.loot.rows[1].wish) Run(1) end" + nl)
s = s.replace(a, pre + a)
open(p, "wb").write(s.encode("utf-8"))
