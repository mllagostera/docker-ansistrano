FROM cgr.dev/chainguard/wolfi-base:latest

LABEL description="Ansistrano deploy and rollback, based on Wolfi (Chainguard)"

# Python version shared by ansible-core and the unversioned `python3` command.
# On Wolfi, py3.X-ansible-core only ships /usr/bin/python3.X; `python3` comes
# from python3-as-3.X. Images built on top of this one run `python3` directly
# (e.g. ansible-deploy's check_versions_report.py), so keep both on the same
# version and fail the build if either is missing.
ARG PYTHON_VERSION=3.13

RUN apk upgrade --no-cache && \
	apk add --no-cache "py${PYTHON_VERSION}-ansible-core" "python3-as-${PYTHON_VERSION}" openssh-client sshpass && \
	python3 --version && ansible-playbook --version && \
	ansible-galaxy install ansistrano.deploy ansistrano.rollback && \
	rm -rf /tmp/* /root/.ansible/tmp
