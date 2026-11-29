import posix_ipc
import mmap
shm = posix_ipc.SharedMemory(
    name='/comp_aula',
    flags=posix_ipc.O_CREAT,
    size=2048
)
map_shm = mmap.mmap(shm.fileno(), shm.size)

sem_msg = posix_ipc.Semaphore(
    name='/sem_comp_aula',
    flags=posix_ipc.O_CREAT,
    initial_value=0
)

msg=str(input('> '))
bmsg = msg.encode()
map_shm.write(bmsg)
sem_msg.release()
str(input('Pressione enter para encerrar...'))

map_shm.close()
shm.close_fd()
shm.unlink()
sem_msg.unlink()
sem_msg.close()