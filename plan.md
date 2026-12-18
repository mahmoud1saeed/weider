#

## when I store user

1. created or updated user object

    ```dart
    User user = User(
        id: "234234",
        name: "ahmed",
        imageName: null,
        imagePath: null,
        version: 0,
        deleted: false,
        isUploaded: false,
        updatedAt: "25-8-2026",
        ...
    )
    ```

2. store user local

    ```dart
    _local.store(user);
    ```

3. Sync Update User

    ```dart
    syncUser(User user){
        res = await _server.store(user);
        // local version >= server version
        if(res.status == SUCCESS){
            newUser = user.copyWith(isUploaded = true, version: res.version);
            _local.store(newUser); // process that has no effect on UI
            return ;
        }
        // server user version > local user version
        else if(res.status == CONFLICT){  
            // storedServerUser = await _server.get(updatedUser.id);

            throw exception;
        }

        throw exception;
    }
    ```

---

## Sync users when pressed on `Sync IconButton`

1. upload unUploadedUsers

    ```dart
    unUploadedUsers = _local.getUnUnploadedUsers();

    for(var user in unUploadedUsers){
        await syncUser(user);  // if success (it will removed from unUnploadedUsers)
    }
    uploadedUsersFailed = _local.getUnUnploadedUsers();
    if(uploadedUsersFailed.isNotEmpty){
        throw "Failed to upload ${uploadedUsersFailed.length} users"
    }
    ```

2. download unSyncronizedUsers

    ```dart
        try {
            serverUsers = await _server.getUnSyncronizedUsers(); // GET sync?lastSyncNumber
            // getUnSyncronizedUsers() update lasySyncNumber after successed

            _local.storeUsers(serverUsers);

            _local.updateLastSync();
            
        }
        catch (e){
            thow "Failed to get unSync users from server"
        }
    ```
