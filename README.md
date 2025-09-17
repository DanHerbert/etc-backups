# /etc Backups

Local backups for the `/etc` directory of various Linux machines I use.

I personally use this because my backups are only configured for my home
directory, so my `/etc` files are not covered in those backups otherwise.

## Setup

Setup is as follows:

1. Use [`etckeeper`](https://etckeeper.branchable.com/) on each device to turn
   the `/etc` folder into a git repository.
1. Create a bare clone of those git repos into this repo with the directory
   naming convention `./etc-<MACHINE_NAME>/`.
    ```sh
    git clone --bare -- file:///etc "etc-$(hostname)"
    ```
1. Mark this repo globally as "safe", since the `update-all.sh` script will be
   running as root and have trouble running otherwise. Note the wildcard at the
   end which is intentional.
    ```sh
        sudo git config --system safe.directory '/path/to/this/repo/*'
    ```
1. Add the cloned bare repo as an origin for the `/etc` repo.
    ```sh
    etckeeper vcs remote add origin file:///path/to/etc-$(hostname)/from/step/2
    ```
1. In `/etc/etckeeper/etckeeper.conf`, modify `PUSH_REMOTE` to include origin:
    ```ini
    PUSH_REMOTE="origin"
    ```
1. Create a file named `./systemd-timer/etc-backups.conf` following the example
   file, setting REPO_ROOT equal to the folder this git repo is contained in.
1. Setup the Systemd units by running `install-systemd.sh` as a superuser.
1. Ensure this repo folder is included in any automatic backups. In my case, my
   home folder is backed up automatically by [Borg](https://www.borgbackup.org/)
   / [Pika](https://apps.gnome.org/PikaBackup/), so any repos cloned here will
   get included in those backups automatically.
