'use strict';

'require form';
'require fs';
'require uci';
'require view';

return view.extend({

	load: function () {
		return uci.load('p910nd').catch(function () { }).then(function () {
			return Promise.all([
				// existing lp character nodes (data[0])
				fs.exec_direct('/usr/bin/find', ['-L', '/dev', '-maxdepth', '3', '-type', 'c', '-name', 'lp[0-9]']).catch(function () {
					return '';
				}).then(function (data) {
					if (!data) return [];
					return data.trim().split('\n').sort();
				})
			]);
		});
	},

	render: function (data) {
		var m, s, o;
		var nodes = data[0] || [];

		m = new form.Map('p910nd', _('RAW 打印服务（9100）'),
			_('通过 9100 RAW 端口把 USB 打印机共享到局域网。配置保存后由 p910nd 服务生效。'));

		s = m.section(form.NamedSection, 'p910nd', 'p910nd');

		// 启用服务
		o = s.option(form.Flag, 'enabled', _('启用服务'), _('开关此 RAW 打印端口。'));
		o.rmempty = false;

		// 双向通信
		o = s.option(form.Flag, 'bidirectional', _('双向通信'),
			_('允许打印机向主机回传状态；USB 热插拨时会自动识别。'));
		o.rmempty = false;

		// 原始端口
		o = s.option(form.ListValue, 'port', _('原始端口'),
			_('本机 TCP 监听端口，9100 起依次顺延。'));
		for (var i = 0; i < 10; i++)
			o.value(String(i), 9100 + i);
		o.rmempty = true;

		// 设备节点
		o = s.option(form.ListValue, 'device', _('设备节点'),
			_('USB 打印机对应的字符设备节点（/dev/usb/lp*）。'));
		nodes.forEach(function (node) { o.value(node, node); });
		o.placeholder = '/dev/usb/lp0';
		o.rmempty = true;

		return m.render();
	}
});
