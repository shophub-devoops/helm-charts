# helm-charts

Helm chart-ovi napisani za **ShopHub** platformu. Ovo je IaC repo iz
specifikacije 5.3 — ovde žive svi chart-ovi koje sam ja napisao. Tuđi chart-ovi
(CNPG, kube-prometheus-stack, Loki, Tempo) se **ne** kopiraju ovde, nego se
referenciraju iz [`kube-state`](https://github.com/shophub-devoops/kube-state)
repoa.

## Struktura

```
helm-charts
└── charts/
    ├── shop/            # tanak chart koji renderuje jedan Shop CR
    ├── shop-operator/   # operator Deployment + RBAC + 3 CRD-a
    └── shophub/         # ShopHub backend + baza + RBAC + JWT + ServiceMonitor
```

## Chart-ovi

| Chart | Šta instalira | Napomena |
|-------|---------------|----------|
| **shop-operator** | Operator Deployment, ClusterRole/Binding, Service, ServiceAccount, tri CRD-a (`Shop`, `DiscordChannel`, `Wallet`), i `PrometheusRule` sa alarmima | Slika se objavljuje zasebno kao `shop-operator-controller` da ne bi bilo OCI kolizije imena sa chart-om |
| **shophub** | ShopHub backend Deployment, RBAC preko namespace-a (upravlja `Shop` CR-ovima), CNPG bazu, JWT Secret, Service i ServiceMonitor | Zavisi od CRD-ova operatora i prometheus-operator CRD-ova (ServiceMonitor) u klasteru |
| **shop** | Jedan `Shop` CR + opcioni Discord webhook Secret | Za brzo ručno pravljenje / testiranje bez ShopHub UI-ja |

## Objavljivanje (OCI)

`helm-publish` CI workflow pakuje i gura chart-ove na DockerHub kao OCI
artefakte:

```
oci://registry-1.docker.io/urospetraskovic/shop-operator
oci://registry-1.docker.io/urospetraskovic/shophub
```

Verzija se uzima iz `Chart.yaml` polja `version` (ne iz git taga). `kube-state`
pinuje tačne verzije koje deploy-uje.

## Lokalni razvoj

```bash
# lint svih chart-ova (isto kao helm-lint CI)
helm lint charts/shop charts/shop-operator charts/shophub

# renderuj chart da vidiš generisane manifeste
helm template charts/shop-operator

# instaliraj operator u lokalni klaster
helm install shop-operator charts/shop-operator -n shop-operator-system --create-namespace
```

## CI

- **helm-lint** — `helm lint` na svakom chart-u, na svakom PR-u.
- **helm-publish** — pakuje i gura chart-ove na OCI registry na `main` / tagovima.
- **commit-lint** — Conventional Commits.
