// SPDX-License-Identifier: GPL-2.0
#include <linux/cdev.h>
#include <linux/compat.h>
#include <linux/device.h>
#include <linux/err.h>
#include <linux/fs.h>
#include <linux/init.h>
#include <linux/module.h>
#include <linux/uaccess.h>
#include <linux/version.h>

#include "zigcalc_ioctl.h"

#define DEVICE_NAME "zigcalc"

extern s32 zigcalc_execute(u32 operation, s32 a, s32 b, s32 *result);

static dev_t zigcalc_dev;
static struct cdev zigcalc_cdev;
static struct class *zigcalc_class;
static struct device *zigcalc_device;

static long zigcalc_ioctl(struct file *file, unsigned int command,
                          unsigned long argument)
{
    struct zigcalc_request request;
    void __user *user_request = (void __user *)argument;
    u32 operation;
    long status;

    (void)file;

    switch (command) {
    case ZIGCALC_IOC_ADD:
        operation = ZIGCALC_OP_ADD;
        break;
    case ZIGCALC_IOC_SUB:
        operation = ZIGCALC_OP_SUB;
        break;
    case ZIGCALC_IOC_MUL:
        operation = ZIGCALC_OP_MUL;
        break;
    case ZIGCALC_IOC_DIV:
        operation = ZIGCALC_OP_DIV;
        break;
    default:
        return -ENOTTY;
    }

    if (copy_from_user(&request, user_request, sizeof(request)) != 0)
        return -EFAULT;

    /*
     * The pointer passed to Zig addresses this kernel-local structure.
     * Never pass the original __user pointer into Zig.
     */
    status = zigcalc_execute(operation, request.a, request.b,
                             &request.result);
    if (status != 0)
        return status;

    if (copy_to_user(user_request, &request, sizeof(request)) != 0)
        return -EFAULT;

    return 0;
}

#ifdef CONFIG_COMPAT
static long zigcalc_compat_ioctl(struct file *file, unsigned int command,
                                 unsigned long argument)
{
    return zigcalc_ioctl(file, command,
                         (unsigned long)compat_ptr(argument));
}
#endif

static const struct file_operations zigcalc_fops = {
    .owner = THIS_MODULE,
    .unlocked_ioctl = zigcalc_ioctl,
#ifdef CONFIG_COMPAT
    .compat_ioctl = zigcalc_compat_ioctl,
#endif
};

static int __init zigcalc_init(void)
{
    int status;

    status = alloc_chrdev_region(&zigcalc_dev, 0, 1, DEVICE_NAME);
    if (status != 0) {
        pr_err(DEVICE_NAME ": failed to allocate a device number: %d\n",
               status);
        return status;
    }

    cdev_init(&zigcalc_cdev, &zigcalc_fops);
    zigcalc_cdev.owner = THIS_MODULE;

    status = cdev_add(&zigcalc_cdev, zigcalc_dev, 1);
    if (status != 0) {
        pr_err(DEVICE_NAME ": cdev_add failed: %d\n", status);
        goto err_unregister_region;
    }

#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 4, 0)
    zigcalc_class = class_create(DEVICE_NAME);
#else
    zigcalc_class = class_create(THIS_MODULE, DEVICE_NAME);
#endif
    if (IS_ERR(zigcalc_class)) {
        status = PTR_ERR(zigcalc_class);
        pr_err(DEVICE_NAME ": class_create failed: %d\n", status);
        goto err_cdev_del;
    }

    zigcalc_device = device_create(zigcalc_class, NULL, zigcalc_dev, NULL,
                                   DEVICE_NAME);
    if (IS_ERR(zigcalc_device)) {
        status = PTR_ERR(zigcalc_device);
        pr_err(DEVICE_NAME ": device_create failed: %d\n", status);
        goto err_class_destroy;
    }

    pr_info(DEVICE_NAME ": registered major=%u minor=%u\n",
            MAJOR(zigcalc_dev), MINOR(zigcalc_dev));
    return 0;

err_class_destroy:
    class_destroy(zigcalc_class);
err_cdev_del:
    cdev_del(&zigcalc_cdev);
err_unregister_region:
    unregister_chrdev_region(zigcalc_dev, 1);
    return status;
}

static void __exit zigcalc_exit(void)
{
    device_destroy(zigcalc_class, zigcalc_dev);
    class_destroy(zigcalc_class);
    cdev_del(&zigcalc_cdev);
    unregister_chrdev_region(zigcalc_dev, 1);
    pr_info(DEVICE_NAME ": unloaded\n");
}

module_init(zigcalc_init);
module_exit(zigcalc_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Sistemas Operacionais - Zig 0.16.0");
MODULE_DESCRIPTION("Character device exposing Zig arithmetic through ioctl");
