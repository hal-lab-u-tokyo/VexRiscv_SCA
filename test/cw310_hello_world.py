###
#   Copyright (C) 2026 University of Tsukuba
#   
#   File:          /test/cw310_hello_world.py
#   Project:       VexRiscv_SCA
#   Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
#   Created Date:  29-11-2026 17:29:47
#   Last Modified: 08-12-2026 14:39:37
###
from logging import warning
import sys
import time

import chipwhisperer as cw
from cw_plugins.targets import CW310ShellBase, VexRiscvMixin, UartLiteMixin
from cw_plugins.targets.utils import *

from argparse import ArgumentParser
import os

import asyncio
import codecs

PROGRAM_NAME = "hello/hello.{platform}.{memory_config}.elf"
PROGRAM_DIR = os.path.dirname(os.path.abspath(__file__))


class CW310VexRiscv(VexRiscvMixin, CW310ShellBase):
    @staticmethod
    def getPlatformName():
        return "cw310"
    @staticmethod
    def isBsfileSupported():
        return True
    def go(self):
        pass
    def getExpected(self):
        pass
    def loadEncryptionKey(self, key):
        pass
    def loadInput(self, inputtext):
        pass
    def readOutput(self):
        pass

class CW310VexRiscvUartLite(UartLiteMixin, CW310VexRiscv):
    @staticmethod
    def getPlatformName():
        return "cw310-uartlite"
    @staticmethod
    def isBsfileSupported():
        return True
    def go(self):
        pass
    def getExpected(self):
        pass
    def loadEncryptionKey(self, key):
        pass
    def loadInput(self, inputtext):
        pass
    def readOutput(self):
        pass

def parse_args():
    parser = ArgumentParser()
    parser.add_argument('bsfile', type=str)
    parser.add_argument('--timeout', type=int, default=3, \
                        help='end time of the test')
    parser.add_argument('--program', type=str, 
                        help='path to the program to be run')
    parser.add_argument("--hwh-file", type=str, \
                        help='path to the hwh file')
    parser.add_argument("--hard-serial", action="store_true", \
                        help='use the hard serial port')
    parser.add_argument("--serial-port", type=str, default=None, \
                        help='serial port to use (default: auto-detect)')
    return parser.parse_args()

async def update(target):
    decoder = codecs.getincrementaldecoder("utf-8")(errors="backslashreplace")
    try:
        while True:
            buf_size = target.get_recv_buffer_bytes()
            if buf_size > 0:
                buf = target.recv_bytes(buf_size)
                print(decoder.decode(buf), end="", flush=True)
            await asyncio.sleep(0.1)
    except asyncio.CancelledError:
        pass
    finally:
        print(decoder.decode(b"", final=True), end="", flush=True)

async def update_wrapper(target, timeout):
    await asyncio.wait_for(update(target), timeout)

def main():
    args = parse_args()

    if args.hwh_file is not None:
        mem_config = vivado_parse_memory_config(args.hwh_file)
        # try to detect serial peripheral implementation from the hwh file
        memory_map = vivado_parse_memmap(args.hwh_file, "/usb_interface_0")
        if args.hard_serial:
            try:
                _ = memory_map.axi_uartlite_0
                target_class = CW310VexRiscvUartLite
            except AttributeError:
                sys.exit("hwh file does not contain axi_uartlite_0. Please check the hwh file and the design.")
        else:
            try:
                _ = memory_map.axi_buffer_0
                target_class = CW310VexRiscv
            except AttributeError:
                sys.exit("hwh file does not contain axi_buffer_0. If your target design uses axi_uartlite_0, please specify --hard-serial option.")
    else:
        mem_config = MemoryConfig.UNKNOWN
        target_class = CW310VexRiscv

    if args.program is None:
        if mem_config == MemoryConfig.UNKNOWN:
            warning("Memory configuration is unknown. Please check the HWH file.Using default program for split-bram configuration.")
            mem_config = MemoryConfig.SPLIT_BRAM
        args.program = os.path.join(PROGRAM_DIR, PROGRAM_NAME.format(platform=target_class.getPlatformName(), memory_config=mem_config.value))
    
    target = cw.target(None, target_class, force=True, \
                       program=args.program, bsfile=args.bsfile, \
                       serial_port=args.serial_port,
                        hwh_file=args.hwh_file, verbose=True)


    asyncio.run(update_wrapper(target, args.timeout))

    target.reset()

    target.close()

if __name__ == '__main__':
    main()
