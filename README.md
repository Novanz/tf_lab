# tf_lab

```bash
cd vm_dir
# important to use v0.7
tofu init
tofu apply -auto-approve
# when its done
ansible-playbook -i "$(tofu output -raw vm1_ip)," -u user --private-key ~/.ssh/id_ed25519 playbook.yml[27;5;106~
```
