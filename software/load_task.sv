// software/load_task.sv

task automatic load_program_hex(
    input  string file_path,
    output logic [31:0] target_array [0:1023]
);
    int file;

    // 1. Check if the file exists
    file = $fopen(file_path, "r");
    if (file == 0) begin
        $display("[ERROR] Cannot open file: %s", file_path);
        $finish;
    end
    $fclose(file);

    // 2. Load hex contents into the array
    $readmemh(file_path, target_array);
    $display("[INFO] Successfully loaded '%s'\n", file_path);
endtask
