# syntax=docker/dockerfile:1.29@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

# Backup agent for per-app restic backups on Kubernetes.
# Used in two roles:
#   - as a sidecar in the app pod: restic, rclone, kubectl and jq at hand, the
#     app PVCs mounted, idling via `tail -f /dev/null`
#   - as a CronJob trigger: runs `kubectl exec sts/<app> -c backup-agent --
#     /scripts/backup.sh` (command override)

FROM registry.k8s.io/kubectl:v1.37.4@sha256:ffa73f706fa1bd37dee6b5300670334b0275a8754ac263f7623b1ff51e219c21 AS kubectl
FROM rclone/rclone:1.76@sha256:62dae32d3bf7a5d665b6bdb184ae8a154f94a4ef3481de0172d9f25768166134 AS rclone
FROM restic/restic:0.20.0@sha256:93999df80d4ac6cb148e82d2ef1fe6a81996f17ff535e772723538211b31555a AS restic

FROM alpine:3@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

# openssh-client + openssl: for a CronJob that pushes a TLS certificate to a
# device over SSH and verifies the certificate it serves afterwards.
RUN apk add --no-cache \
        bash \
        ca-certificates \
        coreutils \
        jq \
        openssh-client-default \
        openssl

COPY --from=kubectl /bin/kubectl          /usr/local/bin/kubectl
COPY --from=rclone  /usr/local/bin/rclone /usr/local/bin/rclone
COPY --from=restic  /usr/bin/restic       /usr/local/bin/restic

WORKDIR /tmp
CMD ["tail", "-f", "/dev/null"]
