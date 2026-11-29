import posix_ipc
import mmap
shm = posix_ipc.SharedMemory(
    name='/comp_aula',
    flags=posix_ipc.O_RDONLY
)
shm_map = mmap.mmap(
    shm.fileno(),
    shm.size
)
bmsg = shm_map.read()
msg=bmsg.decode()
print(msg)
shm_map.close()
shm.close_fd()
