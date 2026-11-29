import posix_ipc
import mmap
shm = posix_ipc.SharedMemory(
    name='/msg_chat',
    flags=posix_ipc.O_RDONLY
)
shm_map = mmap.mmap(
    shm.fileno(),
    shm.size
)
sem_msg = posix_ipc.Semaphore(
    name='/sem_chat',
    flags = posix_ipc.O_RDWR
)
lock = posix_ipc.Semaphore(
    name='/lock_chat'
) #nao eh necessario colocar flags pois o padrao eh de leitura e escrita
msg=None
while msg!='':
    sem_msg.acquire()
    shm_map.seek(0)
    lock.acquire()
    bmsg = shm_map.read()
    lock.release()
    p = bmsg.find(b'\0')
    bmsg = bmsg[:p]
    msg=bmsg.decode()
    print(msg)
    
shm_map.close()
shm.close_fd()
sem_msg.close()
lock.close()
