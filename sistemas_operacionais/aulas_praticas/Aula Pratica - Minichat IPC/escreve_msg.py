import posix_ipc
import mmap
shm = posix_ipc.SharedMemory(
    name='/msg_chat',
    flags=posix_ipc.O_CREAT,
    size=2048
)
map_shm = mmap.mmap(shm.fileno(), shm.size)

sem_msg = posix_ipc.Semaphore(
    name='/sem_chat',
    flags=posix_ipc.O_CREAT,
    initial_value=0
)
lock = posix_ipc.Semaphore(
    name='/lock_chat',
    flags=posix_ipc.O_CREAT,
    initial_value=1
)
msg = None
while msg!='':
    msg=str(input('> '))
    bmsg = msg.encode()
    map_shm.seek(0)
    lock.acquire()
    map_shm.write(bmsg+b'\0')
    lock.release()
    sem_msg.release()

map_shm.close()
shm.close_fd()
shm.unlink()
sem_msg.unlink()
sem_msg.close()
lock.unlink()
lock.close()