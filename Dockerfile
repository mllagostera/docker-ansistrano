FROM cgr.dev/chainguard/wolfi-base:latest

LABEL description="Ansistrano deploy and rollback, based on Wolfi (Chainguard)"

# Python version shared by ansible-core and the unversioned `python3` command.
# On Wolfi, py3.X-ansible-core only ships /usr/bin/python3.X; `python3` comes
# from python3-as-3.X. Images built on top of this one run `python3` directly
# (e.g. ansible-deploy's check_versions_report.py), so keep both on the same
# version and fail the build if either is missing.
ARG PYTHON_VERSION=3.13

# Role versions are pinned in requirements.yml. The download is retried to ride
# out short network failures.
RUN --mount=type=bind,source=requirements.yml,target=/mnt/requirements.yml \
	apk upgrade --no-cache && \
	apk add --no-cache "py${PYTHON_VERSION}-ansible-core" "python3-as-${PYTHON_VERSION}" openssh-client sshpass && \
	python3 --version && ansible-playbook --version && \
	for attempt in 1 2 3 4; do \
		ansible-galaxy role install -r /mnt/requirements.yml && break; \
		[ "$attempt" -lt 4 ] || exit 1; \
		sleep $((attempt * 10)); \
	done && \
	rm -rf /tmp/* /root/.ansible/tmp
