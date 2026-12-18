CFLAGS_COMMON = -std=gnu11 -Wall -Wextra -Werror -Iinc

.PHONY: test avr clean
test:
	gcc $(CFLAGS_COMMON) -g -fsanitize=address,undefined test/test_host.c src/ring_buffer.c src/cmd.c -o build/test_host
	./build/test_host

avr:
	avr-gcc $(CFLAGS_COMMON) -mmcu=atmega328p -DF_CPU=16000000UL -Os -g \
	  src/main.c src/uart_avr.c src/ring_buffer.c src/cmd.c -o build/firmware.elf
	avr-objcopy -O ihex -R .eeprom build/firmware.elf build/firmware.hex
	avr-size build/firmware.elf

clean:
	rm -rf build/*
