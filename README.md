UDF compiler (based on CDK).

./udf test.udf
./udf test.udf --target xml
yasm -felf32 test.asm
ld -m elf_i386 -o test test.o -L$HOME/compiladores/root/usr/lib -lrts
./test
