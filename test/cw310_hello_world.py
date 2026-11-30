###
#   Copyright (C) 2026 University of Tsukuba
#   
#   File:          /test/cw310_hello_world.py
#   Project:       VexRiscv_SCA
#   Author:        Takuya Kojima in University of Tsukuba (tkojima@lila.cs.tsukuba.ac.jp)
#   Created Date:  29-11-2026 17:29:47
#   Last Modified: 29-11-2026 17:31:06
###

import chipwhisperer as cw
from cw_plugins.targets import CW310ShellBase, VexRiscvMixin
from argparse import ArgumentParser
import os

import asyncio
import codecs

PROGRAM_NAME = "hello/hello.cw310.elf"
PROGRAM_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), PROGRAM_NAME)

class CW310VexRiscv(VexRiscvMixin, CW310ShellBase):
    def getPlatformName(self):
        return "cw310"
    def isBsfileSupported(self):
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
    parser.add_argument('--program', type=str, default=PROGRAM_PATH, \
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

    target = cw.target(None, CW310VexRiscv, force=True, \
                       program=args.program, bsfile=args.bsfile, \
                        hwh_file=args.hwh_file, verbose=True)


    asyncio.run(update_wrapper(target, args.timeout))

    target.reset()

    target.close()

if __name__ == '__main__':
    main()
