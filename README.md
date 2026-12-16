# Kind Kubernetes scaling demo

External NGINX forwards requests to Traefik inside kind. Traefik reads the Ingress rules and routes traffic to the Odoo or Patient Embrace Service. Each application has its own namespace. Odoo uses a PostgreSQL container outside Kubernetes. Patient Embrace runs separately with its existing sample data.

## Run locally

Install Docker with Compose, kind, kubectl, Helm, and Git. From the repository root, clone your authorized source repositories into the paths below. Replace the two URL placeholders with your private clone URLs.

```bash
git clone <odoo-addons-url> odoo/addons
git clone <patient-embrace-url> apps/patient-embrace
cp .env.example .env
```

Set a local demo password in `.env`. Use letters and numbers so Compose and the deployment script read the same value. Then run:

```bash
bash scripts/prepare-cluster.sh
bash scripts/build-and-load-images.sh
bash scripts/deploy-local.sh
kubectl --context kind-scaling-demo get pods,svc,ingress -A
```

Open [Patient Embrace](http://patient.localhost:8081) and [Odoo](http://odoo.localhost:8081). On first launch, create a disposable Odoo database through the database manager and install the required add-ons. Use demo data only. The single Odoo Pod uses local container storage, so its filestore can be lost when the Pod is replaced.

## Show frontend scaling

```bash
bash scripts/scale-frontend.sh
kubectl --context kind-scaling-demo -n patient-embrace scale deployment/patient-embrace-frontend --replicas=2
```

Open the same frontend URL before and after scaling. To scale the Odoo backend later, first configure shared persistent filestore and verify sessions and scheduled jobs.

## Add Argo CD

After bringing up the local images and database, install Argo CD using its upstream installation instructions, then run:

```bash
kubectl --context kind-scaling-demo apply -f k8s/argocd/application.yaml
kubectl --context kind-scaling-demo -n argocd get applications
```

Argo CD reconciles the manifests from `main`. Run the manual scaling walkthrough before enabling Argo CD self-healing, or change the replica count in Git to demonstrate scaling through GitOps. CI checks the Kustomize render. Shared SaaS, AI, monitoring, and production data migration are future stages.

## Stop

```bash
docker compose -f compose.gateway.yaml down
docker compose -f compose.postgres.yaml down
kind delete cluster --name scaling-demo
```

Compose preserves the PostgreSQL volume.
