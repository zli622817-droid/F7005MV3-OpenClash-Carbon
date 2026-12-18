'use strict';

'require fs';
'require uci';
'require network';
'require ui';
'require view';

return view.extend({

	load: function () {
		return uci.load('p910nd').catch(function () { }).then(function () {
			return Promise.all([
				// p910nd UCI sections (data[0]) — sections() returns a sync array
				Promise.resolve(uci.sections('p910nd')),
				// character printer nodes under /dev/usb/lp* (data[1])
				fs.exec_direct('/usr/bin/find', ['-L', '/dev', '-maxdepth', '3', '-type', 'c', '-name', 'lp[0-9]']).catch(function () {
					return '';
				}).then(function (data) {
					if (!data) return [];
					return data.trim().split('\n').sort();
				}),
				// network devices (data[2])
				network.getDevices().catch(function () { return []; }),
				// system uptime (data[3])
				fs.read('/proc/uptime').catch(function () { return ''; }),
				// memory info (data[4])
				fs.read('/proc/meminfo').catch(function () { return ''; })
			]);
		});
	},

	_formatUptime: function (raw) {
		var sec = parseInt((raw || '').trim().split(/\s+/)[0], 10);
		if (isNaN(sec)) return '—';
		var d = Math.floor(sec / 86400);
		var h = Math.floor((sec % 86400) / 3600);
		var m = Math.floor((sec % 3600) / 60);
		if (d > 0) return d + '天 ' + h + '时';
		if (h > 0) return h + '时 ' + m + '分';
		return m + '分';
	},

	_formatMem: function (raw) {
		var total = 0, free = 0, line, parts;
		(raw || '').split('\n').forEach(function (l) {
			parts = l.split(/\s+/);
			if (parts[0] === 'MemTotal:') total = parseInt(parts[1], 10);
			if (parts[0] === 'MemFree:') free = parseInt(parts[1], 10);
		});
		if (!total) return '—';
		var used = total - free;
		return Math.round(used / 1024) + ' / ' + Math.round(total / 1024) + ' MB';
	},

	// Match a p910nd section to a printer device node.
	_findSection: function (sections, node) {
		for (var i = 0; i < sections.length; i++) {
			var dev = sections[i].device || '';
			if (dev === node || dev === node.replace('/dev/', '/dev/')) return sections[i];
		}
		return null;
	},

	render: function (data) {
		var sections = data[0] || [];
		var nodes = data[1] || [];
		var devices = data[2] || [];
		var uptime = this._formatUptime(data[3]);
		var mem = this._formatMem(data[4]);

		var online = nodes.length > 0;
		var self = this;

		/* ---------- hero ---------- */
		var hero = E('div', { 'class': 'cb-hero' }, [
			E('div', { 'class': 'cb-hero-id' }, [
				E('div', { 'class': 'cb-hero-icon' }, [
					E('img', { src: L.url('/luci-static/carbon/custom/logo.svg'), alt: 'logo' })
				]),
				E('div', { 'class': 'cb-hero-text' }, [
					E('h2', { 'class': 'cb-hero-title' }, _('打印机服务器')),
					E('p', { 'class': 'cb-hero-sub' }, _('Print Server · 9100 RAW'))
				])
			]),
			E('div', { 'class': 'cb-hero-meta' }, [
				E('div', { 'class': 'cb-meta' }, [
					E('span', { 'class': 'cb-meta-label' }, _('状态')),
					E('span', { 'class': 'cb-meta-val' }, online ? _('在线') : _('未检测到打印机'))
				]),
				E('div', { 'class': 'cb-meta' }, [
					E('span', { 'class': 'cb-meta-label' }, _('运行时长')),
					E('span', { 'class': 'cb-meta-val' }, uptime)
				]),
				E('div', { 'class': 'cb-meta' }, [
					E('span', { 'class': 'cb-meta-label' }, _('内存占用')),
					E('span', { 'class': 'cb-meta-val' }, mem)
				])
			])
		]);

		/* ---------- printer card ---------- */
		var printerRows = [];
		nodes.forEach(function (node) {
			var s = self._findSection(sections, node);
			var enabled = s && s.enabled !== '0' && s.enabled !== '';
			var port = s && s.port != null ? (9100 + parseInt(s.port, 10)) : '—';
			var bidir = s && s.bidirectional === '1';
			printerRows.push(E('div', { 'class': 'cb-device-rates' }, [
				E('span', { 'class': 'cb-device-rate' }, node),
				E('span', { 'class': 'cb-device-rate' }, enabled ? _('已启用') : _('未启用')),
				E('span', { 'class': 'cb-device-rate' }, _('端口') + ' ' + port),
				E('span', { 'class': 'cb-device-rate' }, bidir ? _('双向') : _('单向'))
			]));
		});
		if (printerRows.length === 0) {
			printerRows.push(E('p', { 'class': 'cb-card-note' }, _('当前没有枚举到 USB 打印机设备节点（/dev/usb/lp*）。')));
		}

		var printerCard = E('div', { 'class': 'cb-card' }, [
			E('div', { 'class': 'cb-card-head' }, [
				E('h3', {}, _('打印机')),
				E('span', { 'class': 'cb-card-note' }, nodes.length + ' ' + _('台'))
			]),
			E('div', {}, printerRows)
		]);

		/* ---------- network card ---------- */
		var netRows = [];
		devices.forEach(function (dev) {
			var addrs = [];
			(dev.getIPAddrs() || []).forEach(function (a) { addrs.push(a.split('/')[0]); });
			(dev.getIP6Addrs() || []).forEach(function (a) { addrs.push(a.split('/')[0]); });
			if (addrs.length === 0) return;
			netRows.push(E('div', { 'class': 'cb-device-rates' }, [
				E('span', { 'class': 'cb-device-rate' }, dev.getName()),
				E('span', { 'class': 'cb-device-rate' }, addrs.join(' · '))
			]));
		});
		if (netRows.length === 0) {
			netRows.push(E('p', { 'class': 'cb-card-note' }, _('暂无已连接的网络接口地址。')));
		}

		var netCard = E('div', { 'class': 'cb-card' }, [
			E('div', { 'class': 'cb-card-head' }, [
				E('h3', {}, _('网络')),
				E('span', { 'class': 'cb-card-note' }, _('辅助信息'))
			]),
			E('div', {}, netRows)
		]);

		/* ---------- service card ---------- */
		var svcRows = [];
		sections.forEach(function (s) {
			var enabled = s.enabled !== '0' && s.enabled !== '';
			var port = s.port != null ? (9100 + parseInt(s.port, 10)) : '9100';
			svcRows.push(E('div', { 'class': 'cb-device-rates' }, [
				E('span', { 'class': 'cb-device-rate' }, 'p910nd'),
				E('span', { 'class': 'cb-device-rate' }, _('监听端口') + ' ' + port),
				E('span', { 'class': 'cb-device-rate' }, s.device || '—'),
				E('span', { 'class': 'cb-device-rate' }, enabled ? _('运行中') : _('已停用'))
			]));
		});
		if (svcRows.length === 0) {
			svcRows.push(E('p', { 'class': 'cb-card-note' }, _('尚未配置 9100 RAW 打印服务。')));
		}

		var svcCard = E('div', { 'class': 'cb-card' }, [
			E('div', { 'class': 'cb-card-head' }, [
				E('h3', {}, _('打印服务')),
				E('span', { 'class': 'cb-card-note' }, 'p910nd')
			]),
			E('div', {}, svcRows)
		]);

		return E('div', {}, [hero, printerCard, netCard, svcCard]);
	}
});
