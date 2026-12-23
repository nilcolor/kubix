# Changelog

Kubix is a native macOS Kubernetes client. Versions are read-only plus logs and
shells, except where an entry says otherwise.

## v0.6.1 — 2026-12-23

- **Pods and Deployments open in the cluster you click.** With more than one
  cluster connected, the sidebar highlighted the same row under each of them
  and opened the list, and its namespaces, for only one, whichever was
  clicked. Each row now selects alone and lists its own cluster.

## v0.6 — 2026-12-15

- **Double-click a cluster to connect.** Double-clicking a disconnected or
  failed cluster in the sidebar connects it, like Return on the selected row.
  Neither restarts a connect already in progress, so a second click no longer
  starts the probe, or a browser login, over again.
- **Copy kubectl commands for a pod.** A pod row's context menu and a new
  button beside Logs copy a ready-to-paste `kubectl` command for that pod:
  switch to its context and namespace, copy a file from or to it, open a
  shell, or follow its logs. Kubix never runs them, and still does not need
  `kubectl`.

## v0.5 — 2026-12-01

- **Shells open again on Kubernetes 1.36.** The exec upgrade no longer sends
  `Accept: application/json`, which an EKS 1.36 API server refuses with
  HTTP 406 instead of switching protocols. It now sends no `Accept`, like
  kubectl. Logs were not affected.

## v0.4 — 2026-11-09

- **The cluster dashboard shows real numbers.** Once connected, the pane counts
  ready nodes, warning events the server still retains, and pods, Deployments,
  DaemonSets, StatefulSets, Jobs and CronJobs by state, across all namespaces.
  It refreshes when the pane is selected and every 30 seconds while it stays
  on screen; nothing is polled while a list is open. Each count needs `list` on
  its kind cluster-wide, and one that is refused says so without affecting the
  others.
- **Delete several pods at once.** The pods table takes a multiple selection
  (⌘- or ⇧-click), and **Delete Pod…** joins Shell and Logs in the pane's
  toolbar. The context menu on a selected row acts for the whole selection.
  Each pod is deleted with its own UID precondition, one after another, and a
  refusal for one does not stop the rest. Shell and Logs need exactly one row.
- The confirmation is a sheet naming the pods, namespace and cluster, says a
  controller may create replacements, and has no default button: Return does
  not delete.
- **Filter the namespace list.** The namespace control on Pods and Deployments
  opens a list with a search field: typing narrows it (names that start with
  the text come first), arrows move, Return picks and Escape clears then
  closes. A cluster that denies listing namespaces keeps the typeable field.

## v0.3 — 2026-10-13

- **Delete a pod**, the first write. **Delete Pod…** on a pod row's context menu
  asks first, naming the pod, namespace and cluster, and the request carries the
  listed row's UID as a server-side precondition: a pod recreated under the same
  name since it was listed is refused, not deleted. Normal grace period, no force
  delete. Under a controller this restarts one replica. Needs `delete pods`.
- Deployments offer no delete: it would take every replica with it.

## v0.2 — 2026-10-07

- **List of Deployments, with aggregated logs.** `Deployments` sits beside
  `Pods` under a connected cluster, in the same table with the same namespace
  scope, search, Wide, sort and computed Age. No shell: a deployment has no
  single container to exec into.
- **Logs follow every pod of a deployment in one tab**, each line labelled with
  the pod that logged it. Kubernetes has no aggregated log endpoint, so this is
  one stream per pod, interleaved locally — the same thing `kubectl` does, up to
  50 pods rather than refusing above 5. The pods are found through the
  deployment's ReplicaSets rather than its labels, because a Deployment's
  selector is not required to be unique and matching on labels alone can tail a
  neighbouring deployment's pods. Needs `list replicasets` as well as
  `list pods`.
- One pod being unready does not fail the tab, which matters because a rollout
  always has one. The pod set is fixed until Resume, and the tab says so.
- No CPU or Memory column for deployments: the metrics API reports per pod and
  has no deployment resource.

## v0.1 — "Walking Skeleton" — 2026-09-21

- **Connectivity to Kubernetes clusters** through the kubeconfig's exec
  credential plugins, including browser sign-in and shared, cached credentials.
  AWS EKS is the verified path, with its own sign-in recovery and `aws-vault`
  wrapper handling; any other exec plugin goes through the same generic route.
  Connect is one explicit `GET /version` — selecting a cluster never requests
  anything on its own.
- **List of pods, with console and logs.** A complete paginated snapshot before
  any watch, rendered in a native table with search, Wide, sort, a namespace
  picker that uses the cluster's own list where RBAC allows, CPU and Memory from
  the metrics API, and an Age the app computes because the server's freezes.
- **Shells and log tails share one deck of tabs.** Shells run over a WebSocket
  exec through a same-binary PTY bridge into embedded Ghostty terminals; log
  tails are bounded rings with backpressure and a virtualized viewer, with
  Resume as an explicit new tail rather than a replay.
- **Dashboard mockup** on the cluster overview pane, labelled
  "Design preview — not requested from the cluster".

### Not in either version

Client certificates, notarized distribution, writes of any kind (scale, rollout
restart, delete, edit), and resources beyond pods and deployments.
