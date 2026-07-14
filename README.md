# kserve-k8s

KServe - Model Serving on Kubernetes. A minimal working setup on a local kind cluster.

## What this is

You write one small CRD (an InferenceService). The KServe controller watches it and
generates the full serving stack for that model: a Deployment (with an init container
that pulls the model from object storage), a Service, and an HPA for autoscaling.

This repo installs KServe and deploys a tiny sklearn model to prove the flow end to end.

## Layout

- `infra/install.sh` - installs cert-manager and KServe, sets RawDeployment mode.
- `models/sklearn-iris.yaml` - the one thing you write: `kind: InferenceService`.
- `test/predict.sh` - port-forwards the predictor service and sends a prediction request.
- `test/iris-input.json` - sample request body.

## Prerequisites

- A running Kubernetes cluster (this was built against a local `kind` cluster).
- `kubectl` and `curl` on PATH.

## Run

```
bash infra/install.sh
kubectl apply -f models/sklearn-iris.yaml
kubectl get isvc sklearn-iris -w
bash test/predict.sh
```

Expected output from `predict.sh`:

```
{"predictions":[1,1]}
```

## What KServe generated for you

After the InferenceService is Ready, look at the plain Kubernetes objects it created:

```
kubectl get deploy,svc,hpa,pods -l serving.kserve.io/inferenceservice=sklearn-iris
```

The predictor pod has a `storage-initializer` init container that pulled the model
from the `storageUri` before the model server started.

## Notes

- Deployment mode is RawDeployment (plain Deployment + HPA). This keeps the install
  light and needs no Istio or Knative. Trade-off: no scale-to-zero, which requires
  KServe's serverless (Knative) mode.
- When something breaks, debug the generated Deployment, Service, HPA and pods, not
  the InferenceService object itself. The InferenceService is a controller on top of
  ordinary Kubernetes resources.

## Versions

- cert-manager v1.21.0
- KServe v0.19.0
