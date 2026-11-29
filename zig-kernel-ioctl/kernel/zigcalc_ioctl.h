#ifndef ZIGCALC_IOCTL_H
#define ZIGCALC_IOCTL_H

#include <linux/ioctl.h>
#include <linux/types.h>

/*
 * Interface version 1.
 * Request is copied into kernel memory before calling the Zig function.
 */
#define ZIGCALC_IOC_MAGIC 'Z'

struct zigcalc_request {
    __s32 a;
    __s32 b;
    __s32 result;
};

#define ZIGCALC_IOC_ADD _IOWR(ZIGCALC_IOC_MAGIC, 1, struct zigcalc_request)
#define ZIGCALC_IOC_SUB _IOWR(ZIGCALC_IOC_MAGIC, 2, struct zigcalc_request)
#define ZIGCALC_IOC_MUL _IOWR(ZIGCALC_IOC_MAGIC, 3, struct zigcalc_request)
#define ZIGCALC_IOC_DIV _IOWR(ZIGCALC_IOC_MAGIC, 4, struct zigcalc_request)

#define ZIGCALC_OP_ADD 1U
#define ZIGCALC_OP_SUB 2U
#define ZIGCALC_OP_MUL 3U
#define ZIGCALC_OP_DIV 4U

#endif /* ZIGCALC_IOCTL_H */
