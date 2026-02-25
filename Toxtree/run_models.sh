#!/bin/bash

# ==============================================================================
# Toxtree Batch Processing Runner
#
# USER MANUAL
#
# ------------------------------------------------------------------------------
# PURPOSE
# ------------------------------------------------------------------------------
# This script automates the process of running multiple predictive toxicology
# models from the Toxtree Java application against a single input CSV file.
# It generates separate result files for each model run.
#
# ------------------------------------------------------------------------------
# USAGE
# ------------------------------------------------------------------------------
# ./run_models.sh [-o <output_directory>] <input_file.csv> [model_1 model_2 ...]
#
# ------------------------------------------------------------------------------
# ARGUMENTS
# ------------------------------------------------------------------------------
#   -o <dir>          (Optional) Specify a directory to save results. If you use
#                     this flag, all output files will be placed in <dir>.
#
#   <input_file.csv>  (Required) The path to the input data file containing
#                     chemical structures (e.g., in SMILES format).
#
#   [models...]       (Optional) A space-separated list of models to run. You can
#                     specify models by their short name (e.g., 'ames') or by
#                     their corresponding number. If no models are listed, the
#                     script will run ALL available models sequentially.
#
# ------------------------------------------------------------------------------
# DEFAULT BEHAVIOR (Without -o flag)
# ------------------------------------------------------------------------------
# If the -o flag is NOT provided, the script will automatically create a new,
# unique directory inside the 'output/' folder. This new directory will be
# named using the input file's name and a timestamp to prevent overwriting
# previous results (e.g., 'output/my_data_results_20260218-133000/').
#
# ------------------------------------------------------------------------------
# EXAMPLES
# ------------------------------------------------------------------------------
# 1. Run 'cramer' and 'eye' models on 'data.csv', saving to a specific folder:
#    ./run_models.sh -o ./my_results/ data.csv cramer eye
#
# 2. Run models by number (Ames=1, Eye=7) and let the script create a unique folder:
#    ./run_models.sh data.csv 1 7
#
# 3. Run ALL available models and let the script create a unique folder:
#    ./run_models.sh data.csv
#
# ==============================================================================
#!/bin/bash

# ==============================================================================
# Toxtree Batch Processing Runner (macOS/Bash 3.x Compatible)
#
# USER MANUAL
#
# ... (The user manual section is the same) ...
#
# ==============================================================================

# --- Configuration ---
JAR_FILE="Toxtree-3.1.0.1851.jar"
AUTO_OUTPUT_BASE_DIR="output"


# --- Model Definitions (Bash 3.x Compatible) ---
# We use two separate indexed arrays. It is CRUCIAL that the order and number
# of items in both lists match perfectly.
MODEL_SHORT_NAMES=(
  "ames"            # 1
  "biodegradation"  # 2   missing
  "cramer"          # 3
  "cramer2"         # 4
  "cramer3"         # 5    missing
  "dnabinding"      # 6
  "eye"             # 7
  "func"            # 8
  "kroes"           # 9
  "mic"             # 10
  "michael"         # 11
  "moa"             # 12   missing
  "mutant"          # 13
  "protein"         # 14
  "sicret"          # 15
  "smartcyp"        # 16
  "verhaar"         # 17
  "verhaar2"        # 18  missing
)
MODEL_FULL_NAMES=(
  "toxtree.plugins.ames.AmesMutagenicityRules"
  "com.molecularnetworks.start.BiodegradationRules"
  "toxTree.tree.cramer.CramerRules"
  "cramer2.CramerRulesWithExtensions"
  "toxtree.tree.cramer3.RevisedCramerDecisionTree"
  "toxtree.plugins.dnabinding.DNABindingPlugin"
  "eye.EyeIrritationRules"
  "toxtree.plugins.func.FuncRules"
  "toxtree.plugins.kroes.Kroes1Tree"
  "mic.MICRules"
  "michaelacceptors.MichaelAcceptorRules"
  "toxtree.plugins.moa.MOARules"
  "mutant.BB_CarcMutRules"
  "toxtree.plugins.proteinbinding.ProteinBindingPlugin"
  "sicret.SicretRules"
  "toxtree.plugins.smartcyp.SMARTCYPPlugin"
  "verhaar.VerhaarScheme"
  "verhaar2.VerhaarScheme2"
)


# --- Usage Function ---
usage() {
  echo "Usage: $0 [-o <output_directory>] <input_file.csv> [model_name_or_number ...]"
  echo ""
  echo "Available models (by number and name):"
  for i in "${!MODEL_SHORT_NAMES[@]}"; do
    printf "  %2d) %s\n" "$((i+1))" "${MODEL_SHORT_NAMES[$i]}"
  done
  exit 1
}


# --- Argument Handling ---
OUTPUT_DIR=""
while getopts ":o:h" opt; do
  case ${opt} in
    o )
      OUTPUT_DIR=$OPTARG
      ;;
    h )
      usage
      ;;
    \? )
      echo "Invalid Option: -$OPTARG" 1>&2
      usage
      ;;
    : )
      echo "Invalid Option: -$OPTARG requires an argument" 1>&2
      usage
      ;;
  esac
done
shift $((OPTIND -1))

if [[ "$1" == "-h" || "$1" == "--help" || -z "$1" ]]; then
  usage
fi
INPUT_FILE="$1"
shift
if [ ! -f "$INPUT_FILE" ]; then
  echo "Error: Input file not found at '$INPUT_FILE'"
  exit 1
fi


# --- Model Selection Logic (Bash 3.x Compatible) ---
MODELS_TO_RUN=()
if [ "$#" -eq 0 ]; then
  echo "No specific models provided. Running ALL models."
  MODELS_TO_RUN=("${MODEL_FULL_NAMES[@]}")
else
  echo "Running selected models: $@"
  for arg in "$@"; do
    found=false
    # Check if the argument is a number
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
      index=$((arg - 1))
      if [ "$index" -ge 0 ] && [ "$index" -lt ${#MODEL_FULL_NAMES[@]} ]; then
        MODELS_TO_RUN+=("${MODEL_FULL_NAMES[$index]}")
        found=true
      else
        echo "Warning: Model number '$arg' is out of range. Skipping."
      fi
    else
      # It's not a number, so loop through short names to find the index
      for i in "${!MODEL_SHORT_NAMES[@]}"; do
        if [[ "${MODEL_SHORT_NAMES[$i]}" == "$arg" ]]; then
          MODELS_TO_RUN+=("${MODEL_FULL_NAMES[$i]}")
          found=true
          break # Exit the inner loop once found
        fi
      done
    fi

    if [[ "$found" == "false" ]]; then
      echo "Warning: Model '$arg' is not a valid name or number. Skipping."
    fi
  done
fi

if [ ${#MODELS_TO_RUN[@]} -eq 0 ]; then
    echo "Error: No valid models to run."
    usage
fi


# --- Main Loop ---
input_basename_for_dir=$(basename "${INPUT_FILE%.*}")
if [ -z "$OUTPUT_DIR" ]; then
  TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
  OUTPUT_DIR="${AUTO_OUTPUT_BASE_DIR}/${input_basename_for_dir}_results_${TIMESTAMP}"
  echo "Output directory not specified. Creating unique directory inside '$AUTO_OUTPUT_BASE_DIR/': $OUTPUT_DIR"
else
  echo "Using specified output directory: $OUTPUT_DIR"
fi

mkdir -p "$OUTPUT_DIR"
if [ $? -ne 0 ]; then
    echo "Error: Could not create output directory '$OUTPUT_DIR'."
    exit 1
fi

echo ""
echo "Starting Toxtree batch processing for file: $INPUT_FILE"

for model_path in "${MODELS_TO_RUN[@]}"; do
  short_name="unknown"
  # Find the short name by looping through the full names to find the index
  for i in "${!MODEL_FULL_NAMES[@]}"; do
    if [[ "${MODEL_FULL_NAMES[$i]}" == "$model_path" ]]; then
      short_name="${MODEL_SHORT_NAMES[$i]}"
      break
    fi
  done

  OUTPUT_FILE="${OUTPUT_DIR}/${input_basename_for_dir}_${short_name}_results.csv"

  echo "-----------------------------------------------------"
  echo "Running model: $short_name -> $OUTPUT_FILE"
  echo "-----------------------------------------------------"

  java -jar "$JAR_FILE" -n -m "$model_path" -i "$INPUT_FILE" -o "$OUTPUT_FILE"
done

echo ""
echo "All models completed. Results are in the '$OUTPUT_DIR' directory."
