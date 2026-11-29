import posix_ipc
import mmap
shm = posix_ipc.SharedMemory(
    name='/comp_aula',
    flags=posix_ipc.O_CREAT,
    size=2048
)
map_shm = mmap.mmap(shm.fileno(), shm.size)

msg=str(input('> '))
bmsg = msg.encode()
map_shm.write(bmsg)
str(input('Pressione enter para encerrar...'))

map_shm.close()
shm.close_fd()
shm.unlink()