# nf-meta-hlatyping2epp_peptide

Minimal Nextflow connector that reads [nf-core/hlatyping](https://github.com/nf-core/hlatyping) immunotype output and emits a samplesheet consumable by [bmds-tue/nf-meta-mhcquant2epp_peptide](https://github.com/bmds-tue/nf-meta-mhcquant2epp_peptide).

## Usage

```bash
nextflow run https://github.com/bmds-tue/nf-meta-hlatyping2epp_peptide \
  --hlatyping_outdir <path/to/hlatyping/results> \
  --outdir          <out>
```

## Parameters

| Param | Default | Description |
|---|---|---|
| `hlatyping_outdir` | (required) | Path to the hlatyping publish dir (contains `immunotype/<sample>_typing.tsv` files). |
| `outdir` | `.` | Where `samplesheet.csv` is written. |
| `glob` | `immunotype/*_typing.tsv` | Glob applied inside `hlatyping_outdir`. Override if hlatyping changes its publish layout. |

## Output

`${outdir}/samplesheet.csv` with columns:

| Column | Source |
|---|---|
| `sample` | Filename stem of each `_typing.tsv` (e.g. `PBMC009_A_typing.tsv` → `PBMC009_A`). The inner `sample` column of the TSV is a placeholder (`sample_0`) and is intentionally ignored. |
| `alleles` | `typing` column with `HLA-` stripped from each `;`-delimited token. |
| `mhc_class` | Derived from the first allele's gene letter via an explicit whitelist: `A`/`B`/`C`/`E`/`F`/`G` → `I`; any gene starting with `D` (`DRB1`, `DPB1`, `DQB1`, …) → `II`. Unknown gene letters cause the workflow to fail with `Unknown HLA gene letter: '…'`. |

The output is the exact three-column shape that `mhcquant2epp_peptide` accepts as its `--samplesheet` param.

## Test

```bash
nf-test test test/main.nf.test
```
