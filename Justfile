initial-setup:
    ansible-playbook -i inventory.ini playbooks/initial.yml

dependencies-install:
    ansible-playbook -i inventory.ini playbooks/kube-dependencies.yml

control-plane-setup:
    ansible-playbook -i inventory.ini playbooks/control-plane.yml

worker-setup:
    ansible-playbook -i inventory.ini playbooks/control-plane.yml
