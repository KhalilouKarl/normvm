# HG1 Lawyer Review Gate (erbstg_s13c_abschmelzung)

Verify cryptographic signature locally:

```bash
ssh-keygen -Y verify -f allowed_signers -I normvm-reviewer@normvm.org -n normvm-hg1 -s HG1.payload.sig < HG1.payload.txt
```
