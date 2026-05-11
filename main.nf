nextflow.enable.dsl = 2

params.hlatyping_outdir = null
params.outdir           = '.'
params.glob             = 'immunotype/*_typing.tsv'

workflow {

    if (!params.hlatyping_outdir) {
        error "Required param: --hlatyping_outdir <path> (hlatyping publish dir)"
    }

    channel
        .fromPath("${params.hlatyping_outdir}/${params.glob}", checkIfExists: true)
        .map { path -> tuple(path, path) }
        .splitCsv(sep: '\t', header: true, elem: 1)
        .map { path, row ->
            def sample  = path.name.replaceFirst(/_typing\.tsv$/, '')
            def alleles = row.typing.split(';').collect { it.replaceFirst(/^HLA-/, '') }.join(';')
            def gene    = alleles.split(';')[0].takeWhile { it != '*' }
            def cls
            if (gene in ['A', 'B', 'C', 'E', 'F', 'G']) {
                cls = 'I'
            } else if (gene.startsWith('D')) {
                cls = 'II'
            } else {
                error "Unknown HLA gene letter: '${gene}' (from allele '${alleles.split(';')[0]}'). Expected one of A/B/C/E/F/G (class I) or DR*/DP*/DQ* (class II)."
            }
            "${sample},${alleles},${cls}"
        }
        .collectFile(
            name:     'samplesheet.csv',
            storeDir: params.outdir,
            seed:     'sample,alleles,mhc_class',
            newLine:  true,
            sort:     true,
        )
}
