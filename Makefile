PYTHON ?= python3
export PYTHON CPU

.PHONY: help doctor quick audit test fetch ci prepare doctor-proof arithmetic verify rehearse benchmark
help:
	@echo "Offline: make quick | audit | test (after make fetch)"
	@echo "CI: make ci    Proof: make prepare && make verify"
	@echo "Measurement: make rehearse | make benchmark CPU=<idle Linux CPU>"

doctor:
	@./scripts/split_doctor.sh

doctor-proof:
	@./scripts/split_doctor.sh --proof

quick:
	./scripts/verify_split.sh

audit:
	"$(PYTHON)" -B reference/audit_native.py

fetch:
	cargo fetch --locked

test: doctor
	./scripts/test_split.sh

ci: fetch
	$(MAKE) test
	$(MAKE) audit

prepare: doctor-proof
	./scripts/prepare_split.sh

arithmetic:
	./scripts/verify_antt.sh

verify:
	./scripts/verify_split_ready.sh

rehearse:
	./scripts/rehearse_split.sh

benchmark:
	@test -n "$$CPU" || { echo 'Specify an idle CPU with make benchmark CPU=N' >&2; exit 2; }
	./scripts/verify_split_bench.sh --native "$$CPU"
