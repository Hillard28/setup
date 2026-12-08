#!/usr/bin/env fish
set -l CURRENT_DIR $PWD

sudo rm -R ~/.venv/base

uv venv ~/.venv/base
source ~/.venv/base/bin/activate.fish
cd ~/.venv/base
uv add --active \
	black \
	boto3 \
	autograd \
	cython \
	datetime \
	duckdb \
	fastexcel \
	geopandas \
	grequests \
	ipykernel \
	ipython \
	jellyfish \
	jupyter \
	kaleido \
	linearmodels \
	lxml \
	mapclassify \
	matplotlib \
	maturin \
	numpy \
	openpyxl \
	pandas \
	pillow \
	plotly \
	polars \
	pyarrow \
	pypdf \
	pytesseract \
	quackosm \
	requests \
	salib \
	scikit-learn \
	scipy \
	selenium \
	splink \
	statsmodels \
	unidecode \
	xlsxwriter

cd $CURRENT_DIR
