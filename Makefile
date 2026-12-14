.PHONY: check smoke results
check:
	python3 tests/check.py
	python3 methods/check_release.py
	cd global && python3 check.py

smoke:
	bash tests/smoke.sh

results:
	python3 restore.py
