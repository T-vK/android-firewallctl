/* SPDX-License-Identifier: Apache-2.0 */
package app.firewall.notify;

import android.content.Context;
import android.os.SystemClock;
import android.util.Log;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

final class AllowHelper {
    private AllowHelper() {}

    static boolean allowPackage(Context context, String pkg) {
        if (pkg == null || !pkg.matches("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")) {
            return false;
        }
        // Only the helper and root can access this directory. The watcher
        // renames the empty request after checking NetworkPolicyManager.
        File dir = context.createDeviceProtectedStorageContext().getFilesDir();
        if (dir == null) return false;
        String name = "allow-" + UUID.randomUUID() + "-" + pkg;
        File request = new File(dir, name + ".request");
        File ok = new File(dir, name + ".ok");
        File failed = new File(dir, name + ".failed");
        try {
            if (!request.createNewFile()) return false;
            long deadline = SystemClock.elapsedRealtime() + 15000;
            do {
                if (ok.isFile()) return true;
                if (failed.isFile()) return false;
                SystemClock.sleep(150);
            } while (SystemClock.elapsedRealtime() < deadline);
            Log.w("FirewallNotify", "Timed out waiting for firewall watcher for " + pkg);
            return false;
        } catch (IOException e) {
            Log.w("FirewallNotify", "Cannot request network access", e);
            return false;
        } finally {
            request.delete();
            ok.delete();
            failed.delete();
        }
    }
}
