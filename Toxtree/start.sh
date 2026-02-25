#!/bin/bash

# --- Configuration ---
# Set the number of containers/files you want to process.
# For example, if you have files prefix_01.csv to prefix_10.csv, set this to 10.
TOTAL_CONTAINERS=10

# Set the path to your local results directory.
RESULTS_DIR="/Users/wangz35/Documents/toxtree/toxtree/resultJeremy"

# --- Script Logic ---
echo "Starting $TOTAL_CONTAINERS Toxtree containers..."

# Loop from 1 to TOTAL_CONTAINERS
for i in $(seq -f "%02g" 1 $TOTAL_CONTAINERS)
do
  # Define the container name and the input file for this loop iteration
  CONTAINER_NAME="toxtree-runner-$i"
  INPUT_FILE="input/splitFiles/prefix_$i.csv"

  echo "Starting container $CONTAINER_NAME to process $INPUT_FILE"

  # Run the Docker container in the background (detached mode: -d)
  # It will be automatically removed on exit (--rm)
  docker run \
    -d \
    --rm \
    --name "$CONTAINER_NAME" \
    -v "$RESULTS_DIR:/app/output" \
    toxtree-runner \
    ./run_models2.sh "$INPUT_FILE"
done

echo "All containers have been started."

