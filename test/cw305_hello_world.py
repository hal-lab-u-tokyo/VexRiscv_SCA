###
#   Copyright (C) 2024 The University of Tokyo
#   
#   File:          /test/cw305_hello_world.py
#   Project:       sakura-x-vexriscv
#   Author:        Takuya Kojima in The University of Tokyo (tkojima@hal.ipc.i.u-tokyo.ac.jp)
#   Created Date:  17-07-2024 22:25:09
#   Last Modified: 08-12-2026 14:10:16
###
from logging import warning

import chipwhisperer as cw
from cw_plugins.targets import CW305ShellBase, VexRiscvMixin
from cw_plugins.targets.utils import vivado_parse_memory_config,MemoryConfig
from argparse import ArgumentParser
import os

import asyncio
import codecs

PROGRAM_NAME = "hello/hello.cw305.{memory_config}.elf"
PROGRAM_DIR = os.path.dirname(os.path.abspath(__file__))

class CW305VexRiscv(VexRiscvMixin, CW305ShellBase):
    @staticmethod
    def getPlatformName():
        return "cw305"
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
    parser.add_argument('--program', type=str, \
                        help='path to the program to be run')
    parser.add_argument("--hwh-file", type=str, \
                        help='path to the hwh file')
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

    mem_config = vivado_parse_memory_config(args.hwh_file) if args.hwh_file is not None else MemoryConfig.UNKNOWN

    if args.program is None:
        if mem_config == MemoryConfig.UNKNOWN:
            warning("Memory configuration is unknown. Please check the HWH file.Using default program for split-bram configuration.")
            mem_config = MemoryConfig.SPLIT_BRAM
        args.program = os.path.join(PROGRAM_DIR, PROGRAM_NAME.format(memory_config=mem_config.value))

    target = cw.target(None, CW305VexRiscv, force=True,
                       program=args.program, bsfile=args.bsfile, \
                        hwh_file=args.hwh_file, verbose=True)


    asyncio.run(update_wrapper(target, args.timeout))

    target.reset()

    target.close()

if __name__ == '__main__':
    main()
