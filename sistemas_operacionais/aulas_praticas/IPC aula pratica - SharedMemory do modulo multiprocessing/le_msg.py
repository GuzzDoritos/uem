from multiprocessing.shared_memory import SharedMemory

x=SharedMemory(name='area_comp',track=False)
bytes_msg = x.buf.tobytes()
string_lida = bytes_msg.decode()
print(f'string da memoria compartilhada: {string_lida}')
x.close()


