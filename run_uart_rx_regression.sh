set -e
mkdir -p compiled
echo "XCOM UART RX FULL REGRESSION SUITE"

run_test() {
    NAME="$1"
    SOURCE="$2"

    echo "TEST: $NAME"

    iverilog -g2012 -o "compiled/${NAME}.vvp" src/xcom_engine.v "$SOURCE"
    vvp "compiled/${NAME}.vvp"
}

run_test xcom_engine_isa_tb testbench/xcom_engine_isa_tb.v
run_test xcom_uart_rx_software_tb testbench/xcom_uart_rx_software_tb.v
run_test xcom_uart_rx_tolerance_tb testbench/xcom_uart_rx_tolerance_tb.v
run_test xcom_uart_rx_robustness_tb testbench/xcom_uart_rx_robustness_tb.v
run_test xcom_uart_rx_all_bytes_tb testbench/xcom_uart_rx_all_bytes_tb.v
run_test xcom_uart_rx_random_tb testbench/xcom_uart_rx_random_tb.v
run_test xcom_uart_rx_recovery_tb testbench/xcom_uart_rx_recovery_tb.v

echo "ALL XCOM UART RX REGRESSION TESTS PASSED"
