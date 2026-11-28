###
#   Copyright (C) 2024 The University of Tokyo
#   
#   File:          /test/sakura_hello_world.py
#   Project:       sakura-x-vexriscv
#   Author:        Takuya Kojima in The University of Tokyo (tkojima@hal.ipc.i.u-tokyo.ac.jp)
#   Created Date:  17-07-2024 22:25:09
#   Last Modified: 27-11-2026 21:13:36
###

import chipwhisperer as cw
from cw_plugins.targets import SakuraXShellBase, VexRiscvMixin

from argparse import ArgumentParser
from serial import Serial
import os

import asyncio

PROGRAM_NAME = "hello/hello.sakura-x.elf"
PROGRAM_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), PROGRAM_NAME)

class SakuraXVexRiscv(VexRiscvMixin, SakuraXShellBase):
    def getPlatformName(self):
        return "sakura-x"
    def isBsfileSupported(self):
        return False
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
    parser.add_argument('--data-port', type=str)
    parser.add_argument('--reset-port', type=str)
    parser.add_argument('--timeout', type=int, default=3, \
                        help='end time of the test')
    parser.add_argument('--program', type=str, default=PROGRAM_PATH, \
                        help='path to the program to be run')
    parser.add_argument("--hwh-file", type=str, \
                        help='path to the hwh file')
    return parser.parse_args()

async def update(target):
    try:
        while True:
            buf_size = target.get_recv_buffer_bytes()
            if buf_size > 0:
                buf = target.recv_bytes(buf_size)
                print(buf.decode('utf-8'), end='')
            await asyncio.sleep(0.1)
    except asyncio.CancelledError:
        pass

async def update_wrapper(target, timeout):
    await asyncio.wait_for(update(target), timeout)

def main():
    args = parse_args()


    target = cw.target(None, SakuraXVexRiscv, program=args.program, \
                                                data_port = args.data_port, \
                                                reset_port = args.reset_port, \
                                                hwh_file = args.hwh_file,
                                                verbose=True)

    asyncio.run(update_wrapper(target, args.timeout))

    target.reset()

    target.close()


if __name__ == '__main__':
    main()
