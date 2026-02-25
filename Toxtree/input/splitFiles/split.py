import pandas as pd
import os

def split_csv(input_file, rows_per_file):
    """
    Splits a CSV file into multiple smaller files, each with a specified number of rows.
    Each smaller file will contain the header row from the original file.

    Args:
        input_file (str): The path to the input CSV file.
        rows_per_file (int): The number of data rows to include in each smaller file.
    """
    if not os.path.exists(input_file):
        print(f"Error: Input file '{input_file}' not found.")
        return

    try:
        # For very large files, it's more memory-efficient to read in chunks.
        print(f"Reading {input_file} in chunks...")
        chunk_iter = pd.read_csv(input_file, chunksize=rows_per_file)
        header = pd.read_csv(input_file, nrows=0).columns.tolist() # Read header separately

    except Exception as e:
        print(f"Error reading CSV file: {e}")
        return

    file_counter = 1
    for chunk in chunk_iter:
        output_filename = f'{file_counter:02d}.csv'

        # Since the chunk already has a header, we can just save it.
        chunk.to_csv(output_filename, index=False, header=True)
        print(f'Successfully created {output_filename}')
        file_counter += 1

# --- Script Execution ---
# This part will run when you execute the python file.

# Define the input file and the number of rows per output file.
input_filename = 'all.csv'
rows_to_split = 100000

print(f"Starting the process to split {input_filename}...")
split_csv(input_filename, rows_to_split)
print("Splitting process finished.")
