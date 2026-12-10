# HG1 Lawyer Review Gate (inso_15b_x_stgb_266a)

Verify cryptographic signature locally:

```bash
ssh-keygen -Y verify -f allowed_signers -I normvm-reviewer@normvm.org -n normvm-hg1 -s HG1.payload.sig < HG1.payload.txt
```
