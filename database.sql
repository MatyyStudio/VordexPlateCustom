-- Table for tracking monthly limits
CREATE TABLE IF NOT EXISTS `vordex_plate_limits` (
    `identifier` varchar(60) NOT NULL,
    `month` int(2) NOT NULL,
    `year` int(4) NOT NULL,
    `used_count` int(11) DEFAULT 0,
    PRIMARY KEY (`identifier`, `month`, `year`)
);

-- For ESX (if you don't use ox_inventory, which handles items dynamically)
INSERT INTO `items` (`name`, `label`, `weight`) VALUES
('custom_plate', 'Custom Plate', 1);