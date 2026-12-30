# Failure patterns

Match the pod status and the event or log line to one row. BrezyWeather keeps every manifest in `k8s/`, so each fix is a change to a manifest that is applied again.

| Pod status | Event or log line | Cause | Fix |
| --- | --- | --- | --- |
| `CreateContainerConfigError` | `couldn't find key <key> in ConfigMap <namespace>/<name>` | The pod reads a ConfigMap key that doesn't exist. | Compare the key in the Deployment with the keys in the ConfigMap, and correct whichever is wrong. |
| `CreateContainerConfigError` | `configmap "<name>" not found` | The pod reads a ConfigMap that doesn't exist in the namespace. | Correct the ConfigMap name in the Deployment, or add the ConfigMap to the manifest. |
| `ImagePullBackOff` or `ErrImagePull` | `Failed to pull image` | The image name or tag is wrong, or the registry needs credentials. | Correct the image in the Deployment. |
| `CrashLoopBackOff` | `Back-off restarting failed container` | The container starts and then exits. | Read the logs for the error, and fix the setting or command it names. |
| `Pending` | `FailedScheduling` | No node can run the pod. | Read the event for the reason: resource requests, a node selector, or a taint. |
