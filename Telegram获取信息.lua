imports "android.app.AlertDialog"
imports "top.sacz.xphelper.util.ActivityTools"
local userCache = {}

hook("android.app.Application",
lpparam.classLoader,
"attach",
"android.content.Context",
function(it)
end,
function(it)
  XpHelper.initContext(it.thisObject)
  XpHelper.injectResourcesToContext(it.thisObject)
  local loader=invoke(it.thisObject,"getClassLoader")

  hook {
    class = "org.telegram.messenger.MessagesController",
    classloader = loader,
    method = "processUpdateArray",
    params = {
      "java.util.ArrayList","java.util.ArrayList","java.util.ArrayList","boolean","int"},
    before = function(it)
    end,
    after = function(it)
      local users=it.args[1]
      try
        for k,user: users
          if user.getClass().getName():find("TL_user")
            local userID=tostring(user.id)
            userCache[userID]=user
          end
        end
       catch
      end
    end,
  }

  hook {
    class = "org.telegram.ui.ProfileActivity",
    classloader = loader,
    method = "onResume",
    params = {},
    after = function(it)
      local args = it.thisObject.getArguments()
      if args == nil then
        log("Arguments is nil")
        return
      end
      local userID = args.getLong("user_id", -1)
      local id=tostring(userID)
      local fields = {
        ['المعرف الرقمي'] = 'id',
        ['رقم الهاتف'] = 'phone',
        ['اسم المستخدم'] = 'username',
        ['الاسم الأول'] = 'first_name',
        ['اسم العائلة'] = 'last_name',
        ['مفتاح الوصول (Hash)'] = 'access_hash',
        ['حساب مميز'] = 'premium',
        ['موثق'] = 'verified',
        ['جهة اتصال'] = 'contact',
        ['جهة اتصال متبادلة'] = 'mutual_contact',
        ['بوت'] = 'bot',
        ['حساب احتيالي'] = 'scam'
      }

      local lines = {}
      for k, v :userCache
        if tostring(v.id)==id
          for name, field in pairs(fields) do
            local value = v[field]
            table.insert(lines, name..":" .. tostring(value))
          end
          local result = table.concat(lines, "\n") .. "\n"
          local builder = AlertDialog.Builder(ActivityTools.getTopActivity())
          builder.setTitle("معلومات المستخدم")
          builder.setMessage(result)
          builder.setPositiveButton("موافق", {
            onClick = function(dialog, which)
              print("ضغط المستخدم على موافق")
            end
          })
          builder.setNegativeButton("إلغاء", {
            onClick = function(dialog, which)
              print("ضغط المستخدم على إلغاء")
            end
          })
          builder.show()
          break
        end
      end
    end,
  }
end)
