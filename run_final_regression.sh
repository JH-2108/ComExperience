set -e
mkdir -p compiled

echo " XCOM FINAL VERIFICATION REGRESSION"

echo "UART RX REGRESSION"
bash run_uart_rx_regression.sh

echo "SPI TX REGRESSION"
bash run_spi_tx_regression.sh

run_test() {
    NAME="$1"
    SOURCE="$2"

    echo "TEST: $NAME"

    iverilog -g2012 -o "compiled/${NAME}.vvp" \
        src/xcom_engine.v "$SOURCE"

    vvp "compiled/${NAME}.vvp"
}

run_test xcom_spi_rx_tb testbench/xcom_spi_rx_tb.v

run_test xcom_spi_full_duplex_tb \
    testbench/xcom_spi_full_duplex_tb.v

echo " ALL XCOM REGRESSION TESTS COMPLETED"
