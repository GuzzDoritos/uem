from multiprocessing.shared_memory import SharedMemory

x=SharedMemory(name='area_comp',create=True, size=30)
msg=str(input('> '))
msg_b=msg.encode()
x.buf[:len(msg)] = msg_b
str(input('pressione enter para encerrar...'))

x.close()
x.unlink()