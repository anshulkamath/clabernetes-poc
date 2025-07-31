# clabernetes

## Deploying a base k3s cluster

Running `make deploy provision` should be sufficient to get you a working
Kubernetes cluster.
Note that you may have to wait a couple seconds before the `provision` if you
get a timeout error to allow the VMs some time to spin up.

## Deploy Clabernetes Cluster

Once you have a cluster stood up, you'll need to deploy your images to the
docker registry hosted in the cluster (if they are not publicly available).
This can be done as follows:

1. `docker tag <image_name> localhost:5000/<image_name>`
2. `kubectl port-forward -n default svc/docker-registry 5000:5000`
3. `docker push localhost:5000/<image_name>`

Once this is done, you can run `make apply` to deploy your Clabernetes cluster.
Note that you will need the default `topology/ceos.yaml` to exist, 
and you must refer to the image in the docker registry that you've just deployed.
