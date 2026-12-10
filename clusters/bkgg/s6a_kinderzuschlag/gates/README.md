# HG1 Lawyer Review Gate (bkgg_s6a_kinderzuschlag)

Verify cryptographic signature locally:

```bash
ssh-keygen -Y verify -f allowed_signers -I normvm-reviewer@normvm.org -n normvm-hg1 -s HG1.payload.sig < HG1.payload.txt
```
