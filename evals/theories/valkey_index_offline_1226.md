# Valkey C outline offline gate, 2026-12-26

Signal: ~/.local/state/lca/experiments/astra63-valkey-1212/vk4/transcript.log.jsonl
1:1–2 searched sds.c and sds.h and followed with focused reads. This is
not evidence of wasted work. Named fixes are controls for needless indexing.

Freeze Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753. Check the installed
opt-in index across src/*.[ch] and these independently located signatures.
Endpoints use column-one closing braces or single-line declarations.
Require all filtered ranges correct (primary), no failed eligible files,
and bounded responses <= 6100 bytes. Report full vs index bytes, truncation,
parse warnings, time and filtered vs whole file discovery. Compare natural
grep on named targets as a diagnostic. No live calls or spend. Advance only
to live design. Syntax validity and downstream coding remain unproven.

    sds.c sdstrim 771-784
    sds.h sdstrim 247
    sds.h sdslen 132-141
    util.c memtoull 242-295
    adlist.c listAddNodeTail 125-132
    db.c lookupKeyRead 157-159
    object.c createStringObject 379-384
    networking.c addReply 837-852
    networking.c freeClient 2429-2576
    server.c processCommand 4738-5154
    server.h processCommand 3803
    server.h freeClient 3204

Test grader against shifted ranges and wrong names. Preserve snapshots,
raw outputs, failures, code and hashes outside checkout. No changes to
Valkey or provider calls.
