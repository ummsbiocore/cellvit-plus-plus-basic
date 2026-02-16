$HOSTNAME = ""
params.outdir = 'results'  


if (!params.wsi_path){params.wsi_path = ""} 

g_3_0_g_1 = file(params.wsi_path, type: 'any')


process Cellvit_Plus_Plus {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.(geojson|json)$/) "Cellvit_Results/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${wsi_path}$/) "wsi_image/$filename"}
input:
 path wsi_path

output:
 path "*.{geojson,json}"  ,emit:g_1_outputDir00 
 path "${wsi_path}"  ,emit:g_1_tiff_file11 

container "quay.io/viascientific/cellvit-plus-plus:1.0.0"
machineType "g2-standard-(4|8|16)"
containerOptions "--shm-size=10g"

when:
(params.run_cellvit && (params.run_cellvit == "yes"))

script:
model = params.Cellvit_Plus_Plus.model
resolution = params.Cellvit_Plus_Plus.resolution
batch_size = params.Cellvit_Plus_Plus.batch_size
enforce_amp = params.Cellvit_Plus_Plus.enforce_amp
geojson = params.Cellvit_Plus_Plus.geojson
graph = params.Cellvit_Plus_Plus.graph
compression = params.Cellvit_Plus_Plus.compression
binary = params.Cellvit_Plus_Plus.binary
classifier_path = params.Cellvit_Plus_Plus.classifier_path
gpu = params.Cellvit_Plus_Plus.gpu
wsi_properties = params.Cellvit_Plus_Plus.wsi_properties

//* @style @multicolumn:{model},{resolution, batch_size, enforce_amp, geojson},{graph, compression, binary, classifier_path},{gpu, wsi_properties}

enforce_amp_param = enforce_amp.equals("yes") ? "--enforce_amp" : ""
geojson_param = geojson.equals("yes") ? "--geojson" : ""
graph_param = graph.equals("yes") ? "--graph" : ""
compression_param = compression.equals("yes") ? "--compression" : ""
binary_param = binary.equals("yes") ? "--binary" : ""
classifier_arg = classifier_path.equals("") ? "" : "--classifier_path ${classifier_path}"
wsi_properties_arg = wsi_properties.equals("") ? "" : "--wsi_properties '${wsi_properties}'"

model_path = "/workspace/CellViT-plus-plus/checkpoints/${model}"

"""
#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# CellViT++ Diagnostics
# =============================================================================
echo "[DIAG] Script started at \$(date)"
echo "[DIAG] Checking GPU..."
nvidia-smi 2>&1 || echo "[DIAG] nvidia-smi FAILED (no GPU access)"
echo "[DIAG] Checking Python..."
python3 -c "import torch; print(f'[DIAG] torch={torch.__version__}, cuda_available={torch.cuda.is_available()}')" 2>&1 || echo "[DIAG] Python/torch import FAILED"
echo "[DIAG] Checking CUDA headers..."
ls /usr/local/cuda/include/cuda_fp16.h 2>&1 || echo "[DIAG] cuda_fp16.h MISSING"
echo "[DIAG] Diagnostics done"


# =============================================================================
# CellViT++ Single WSI Processing
# =============================================================================

export CUDA_VISIBLE_DEVICES=${gpu}
export RAY_EXPERIMENTAL_NOSET_CUDA_VISIBLE_DEVICES=1

# Save Nextflow work directory for output
WORK_DIR="\$(pwd)"

# Resolve symlink: copy WSI to local path before cd'ing away from work dir
WSI_INPUT="${wsi_path}"
if [ ! -e "\${WSI_INPUT}" ]; then
    echo "ERROR: WSI file not found: \${WSI_INPUT}" >&2
    exit 1
fi
WSI_LOCAL="/tmp/\$(basename "\${WSI_INPUT}")"
cp -L "\${WSI_INPUT}" "\${WSI_LOCAL}"
echo "Copied WSI to local path: \${WSI_LOCAL}"

cd /workspace/CellViT-plus-plus


echo "=============================================="
echo "CellViT++ Cell Segmentation & Classification"
echo "=============================================="
echo "WSI Path:        \${WSI_LOCAL} (from ${wsi_path})"
echo "Model Path:      ${model_path}"
echo "Resolution:      ${resolution}"
echo "Batch Size:      ${batch_size}"
echo "Enforce AMP:     ${enforce_amp}"
echo "GeoJSON:         ${geojson}"
echo "Graph:           ${graph}"
echo "Compression:     ${compression}"
echo "Binary:          ${binary}"
echo "Classifier:      ${classifier_arg}"
echo "GPU:             ${gpu}"
echo "WSI Properties:  ${wsi_properties_arg}"
echo "=============================================="

python3 ./cellvit/detect_cells.py \
    --model ${model_path} \
    --outdir \${WORK_DIR} \
    --gpu ${gpu} \
    --resolution ${resolution} \
    --batch_size ${batch_size} \
    ${enforce_amp_param} \
    ${geojson_param} \
    ${graph_param} \
    ${compression_param} \
    ${binary_param} \
    ${classifier_arg} \
    process_wsi \
    --wsi_path \${WSI_LOCAL} \
    ${wsi_properties_arg}

echo "=============================================="
echo "CellViT++ processing complete!"
echo "Output directory contents:"
ls -lh \${WORK_DIR}
echo "=============================================="
"""

}


workflow {


if (!((params.run_cellvit && (params.run_cellvit == "yes")))){
g_3_0_g_1.set{g_1_tiff_file11}
g_1_outputDir00 = Channel.empty()
} else {

Cellvit_Plus_Plus(g_3_0_g_1)
g_1_outputDir00 = Cellvit_Plus_Plus.out.g_1_outputDir00
g_1_tiff_file11 = Cellvit_Plus_Plus.out.g_1_tiff_file11
}


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
