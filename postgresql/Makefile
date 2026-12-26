EXTENSION = designcalc
DATA = sql/designcalc--1.0.0.sql
DOCS = doc/designcalc.md
REGRESS = designcalc
REGRESS_OPTS = --inputdir=test

PG_CONFIG ?= pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
