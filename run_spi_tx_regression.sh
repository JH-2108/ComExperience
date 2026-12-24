set -e
echo " XCOM SPI TX REGRESSION SUITE"

iverilog -g2012 -o compiled/xcom_spi_tx_tb.vvp src/xcom_engine.v testbench/xcom_spi_tx_tb.v
vvp compiled/xcom_spi_tx_tb.vvp

iverilog -g2012 -o compiled/xcom_spi_cs_tb.vvp src/xcom_engine.v testbench/xcom_spi_cs_tb.v
vvp compiled/xcom_spi_cs_tb.vvp

echo " ALL SPI TX TESTS PASSED"
