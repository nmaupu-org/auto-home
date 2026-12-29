.DEFAULT_GOAL := all

# GOOGLE_PROJECT_ID = kube-99d1265f
# EMAIL_ADDRESS = nic****@n**-s********.fr

# Validate the selected tasks before any prerequisite can touch the cluster.
requested_goals := $(or $(MAKECMDGOALS),$(.DEFAULT_GOAL))
deploy_goals := all argocd cert-manager

ifneq ($(filter $(deploy_goals) google-key.json,$(requested_goals)),)
ifeq ($(strip $(GOOGLE_PROJECT_ID)),)
$(error GOOGLE_PROJECT_ID is required; set it to the Google Cloud project hosting the DNS zone)
endif
endif

ifneq ($(filter $(deploy_goals),$(requested_goals)),)
ifeq ($(strip $(EMAIL_ADDRESS)),)
$(error EMAIL_ADDRESS is required; set it to the ACME account email address)
endif
endif

.PHONY: all
all: argocd

google-key.json:
	# The google service account "home-dns01-solver" needs to exist beforehand
	# Check nix/README.md to know how to create it
	gcloud iam service-accounts keys create google-key.json \
		--iam-account home-dns01-solver@$(GOOGLE_PROJECT_ID).iam.gserviceaccount.com
	kubectl create ns cert-manager || true
	kubectl create secret generic google-dns01-solver \
		--from-file=google-key.json --namespace cert-manager

.PHONY: cert-manager
cert-manager: google-key.json
	helm repo add jetstack https://charts.jetstack.io --force-update
	helm upgrade --install --namespace cert-manager --create-namespace cert-manager jetstack/cert-manager \
		--set crds.enabled=true --values cert-manager-values.yaml
	sed -e 's/@@EMAIL_ADDRESS@@/$(EMAIL_ADDRESS)/' \
	    -e 's/@@GOOGLE_PROJECT_ID@@/$(GOOGLE_PROJECT_ID)/' \
	    cert-manager-issuers-application.yaml | \
	    kubectl -n argocd apply -f -

.PHONY: argocd
argocd: cert-manager
	helm repo add argo https://argoproj.github.io/argo-helm --force-update
	helm repo update argo
	helm upgrade --install --namespace argocd --create-namespace argocd argo/argo-cd \
		--version 9.5.0 \
		--values home/infra/argocd/argocd-values.yaml
	kubectl apply -f bootstrap.yaml
